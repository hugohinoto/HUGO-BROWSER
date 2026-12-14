using System;
using System.Diagnostics;
using System.IO;
using System.Windows.Forms;

internal static class HugoBrowserLauncher
{
    [STAThread]
    private static int Main()
    {
        string root = AppDomain.CurrentDomain.BaseDirectory;
        string script = Path.Combine(root, "Start-HugoBrowser.ps1");
        if (!File.Exists(script))
        {
            MessageBox.Show("Start-HugoBrowser.ps1 が見つかりません。\nHUGO-BROWSER.exe は展開したフォルダー内で実行してください。",
                "HUGO BROWSER", MessageBoxButtons.OK, MessageBoxIcon.Error);
            return 2;
        }

        var psi = new ProcessStartInfo();
        psi.FileName = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.System), "WindowsPowerShell\\v1.0\\powershell.exe");
        psi.Arguments = "-NoLogo -NoProfile -ExecutionPolicy Bypass -File \"" + script.Replace("\"", "\\\"") + "\"";
        psi.WorkingDirectory = root;
        psi.UseShellExecute = false;
        psi.CreateNoWindow = false;

        try
        {
            using (Process p = Process.Start(psi))
            {
                p.WaitForExit();
                if (p.ExitCode != 0)
                {
                    MessageBox.Show("HUGO BROWSER を起動できませんでした。\nエラーコード: " + p.ExitCode +
                        "\n\n詳細は起動時に表示された PowerShell ウィンドウを確認してください。",
                        "HUGO BROWSER", MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
                return p.ExitCode;
            }
        }
        catch (Exception ex)
        {
            MessageBox.Show("起動エラー: " + ex.Message, "HUGO BROWSER",
                MessageBoxButtons.OK, MessageBoxIcon.Error);
            return 1;
        }
    }
}