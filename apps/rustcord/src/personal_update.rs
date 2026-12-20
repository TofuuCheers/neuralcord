use eframe::egui;
use std::process::{Child, Command, Stdio};
use std::time::{Duration, Instant};

pub(crate) const VERSION: &str = include_str!("../personal-version.txt");

pub struct Panel {
    next_check: Instant,
    task: Option<Child>,
    message: String,
    available: bool,
}

impl Default for Panel {
    fn default() -> Self {
        let mut panel = Self { next_check: Instant::now(), task: None, message: String::new(), available: false };
        panel.run("Check");
        panel
    }
}

impl Panel {
    fn run(&mut self, mode: &str) {
        self.next_check = Instant::now() + Duration::from_secs(6 * 3600);
        self.available = false;
        let result = (|| -> std::io::Result<Child> {
            let exe = std::env::current_exe()?;
            let script = exe.with_file_name("Pembaruan.ps1");
            if !script.is_file() {
                return Err(std::io::Error::new(std::io::ErrorKind::NotFound, "Komponen pembaruan belum terpasang"));
            }
            let powershell = std::path::PathBuf::from(std::env::var_os("SystemRoot").unwrap_or_default())
                .join("System32/WindowsPowerShell/v1.0/powershell.exe");
            let mut cmd = Command::new(powershell);
            #[cfg(windows)]
            {
                use std::os::windows::process::CommandExt;
                cmd.creation_flags(0x08000000);
            }
            cmd.args(["-NoProfile", "-NonInteractive", "-ExecutionPolicy", "Bypass", "-File"])
                .arg(script).arg(mode).arg(VERSION.trim()).arg(std::process::id().to_string())
                .stdin(Stdio::null()).stdout(Stdio::piped()).stderr(Stdio::null()).spawn()
        })();
        match result {
            Ok(task) => {
                self.task = Some(task);
                self.message = if mode == "Check" { "Memeriksa rilis. Jika RustCord diperbarui, installer NeuralCord akan disiapkan..." } else { "Menyiapkan dan memverifikasi installer..." }.into();
            }
            Err(e) => self.message = e.to_string(),
        }
    }

    pub fn tick(&mut self, ctx: &egui::Context) {
        if self.task.is_none() && Instant::now() >= self.next_check {
            self.run("Check");
        }
        ctx.request_repaint_after(self.next_check.saturating_duration_since(Instant::now()).max(Duration::from_secs(1)));
        if let Some(job) = self.task.as_mut() {
            match job.try_wait() {
                Ok(Some(_)) => {
                    let job = self.task.take().unwrap();
                    match job.wait_with_output() {
                        Ok(out) => {
                            self.available = out.status.code() == Some(10);
                            self.message = String::from_utf8_lossy(&out.stdout).trim().to_owned();
                            if self.message.is_empty() { self.message = "Gagal memeriksa rilis. Coba lagi.".into(); }
                        }
                        Err(e) => self.message = e.to_string(),
                    }
                }
                Ok(None) => ctx.request_repaint_after(Duration::from_secs(2)),
                Err(e) => { self.task = None; self.message = e.to_string(); }
            }
        }
    }

    pub fn draw(&mut self, ui: &mut egui::Ui) {
        ui.heading("Pembaruan NeuralCord");
        ui.label(format!("Versi terpasang {}", VERSION.trim()));
        ui.add_space(12.0);
        ui.label(&self.message);
        ui.add_space(8.0);
        if self.available && ui.button("Perbarui & buka lagi").clicked() { self.run("Install"); }
        if ui.add_enabled(self.task.is_none(), egui::Button::new("Cek pembaruan")).clicked() { self.run("Check"); }
    }
}
