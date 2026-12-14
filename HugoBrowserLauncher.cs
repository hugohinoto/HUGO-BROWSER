using System;
using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices;
using System.Security.Cryptography.X509Certificates;
using System.Windows.Forms;

internal static class HugoBrowserLauncher
{
    private static readonly Guid GenericVerifyV2 =
        new Guid("00AAC56B-CD44-11d0-8CC2-00C04FC295EE");

    private const uint WTD_UI_NONE = 2;
    private const uint WTD_CHOICE_FILE = 1;
    private const uint WTD_STATEACTION_VERIFY = 1;
    private const uint WTD_STATEACTION_CLOSE = 2;
    private const uint WTD_REVOCATION_CHECK_CHAIN_EXCLUDE_ROOT = 0x80;

    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    private struct WINTRUST_FILE_INFO
    {
        public uint cbStruct;
        public IntPtr pcwszFilePath;
        public IntPtr hFile;
        public IntPtr pgKnownSubject;
    }

    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    private struct WINTRUST_DATA
    {
        public uint cbStruct;
        public IntPtr pPolicyCallbackData;
        public IntPtr pSIPClientData;
        public uint dwUIChoice;
        public uint fdwRevocationChecks;
        public uint dwUnionChoice;
        public IntPtr pFile;
        public uint dwStateAction;
        public IntPtr hWVTStateData;
        public IntPtr pwszURLReference;
        public uint dwProvFlags;
        public uint dwUIContext;
    }

    [DllImport("wintrust.dll", ExactSpelling = true, PreserveSig = true)]
    private static extern uint WinVerifyTrust(
        IntPtr hwnd,
        ref Guid pgActionID,
        ref WINTRUST_DATA pWVTData);

    [STAThread]
    private static int Main()
    {
        string root = AppDomain.CurrentDomain.BaseDirectory;
        string browserRoot = Path.Combine(root, "Browser");

        try
        {
            if (!Directory.Exists(browserRoot))
                throw new InvalidOperationException("Browser フォルダーが見つかりません。ZIP を展開したフォルダーから起動してください。");

            string firefoxExe = FindFirefox(browserRoot);
            VerifyMozillaSignature(firefoxExe);

            string localAppData = Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData);
            string profile = Path.Combine(localAppData, "HUGO-BROWSER", "GeckoProfile");
            Directory.CreateDirectory(profile);

            var psi = new ProcessStartInfo();
            psi.FileName = firefoxExe;
            psi.Arguments = "-no-remote -profile \"" + profile + "\"";
            psi.WorkingDirectory = Path.GetDirectoryName(firefoxExe);
            psi.UseShellExecute = false;
            psi.CreateNoWindow = false;

            MessageBox.Show(
                "Standard Gecko モードで起動します。\n\nTor モードはまだ利用できません。Tor 接続への切替や SOCKS プロキシ設定は行いません。",
                "HUGO BROWSER",
                MessageBoxButtons.OK,
                MessageBoxIcon.Information);

            using (Process process = Process.Start(psi))
            {
                if (process == null)
                    throw new InvalidOperationException("Firefox プロセスを開始できませんでした。");
                process.WaitForExit();
                return process.ExitCode;
            }
        }
        catch (Exception ex)
        {
            MessageBox.Show(
                "HUGO BROWSER を起動できませんでした。\n\n" + ex.Message,
                "HUGO BROWSER",
                MessageBoxButtons.OK,
                MessageBoxIcon.Error);
            return 1;
        }
    }

    private static string FindFirefox(string browserRoot)
    {
        string[] candidates = Directory.GetFiles(browserRoot, "firefox.exe", SearchOption.AllDirectories);
        if (candidates.Length == 0)
            throw new FileNotFoundException("Browser フォルダー内に firefox.exe がありません。");
        if (candidates.Length > 1)
            throw new InvalidOperationException("firefox.exe が複数見つかりました。安全のため起動を中止します。");
        return candidates[0];
    }

    private static void VerifyMozillaSignature(string filePath)
    {
        IntPtr pathPointer = IntPtr.Zero;
        IntPtr fileInfoPointer = IntPtr.Zero;
        WINTRUST_DATA trustData = new WINTRUST_DATA();
        trustData.cbStruct = (uint)Marshal.SizeOf(typeof(WINTRUST_DATA));
        trustData.dwUIChoice = WTD_UI_NONE;
        trustData.fdwRevocationChecks = 0;
        trustData.dwUnionChoice = WTD_CHOICE_FILE;
        trustData.dwStateAction = WTD_STATEACTION_VERIFY;
        trustData.dwProvFlags = WTD_REVOCATION_CHECK_CHAIN_EXCLUDE_ROOT;

        try
        {
            pathPointer = Marshal.StringToCoTaskMemUni(filePath);
            WINTRUST_FILE_INFO fileInfo = new WINTRUST_FILE_INFO();
            fileInfo.cbStruct = (uint)Marshal.SizeOf(typeof(WINTRUST_FILE_INFO));
            fileInfo.pcwszFilePath = pathPointer;

            fileInfoPointer = Marshal.AllocHGlobal(Marshal.SizeOf(typeof(WINTRUST_FILE_INFO)));
            Marshal.StructureToPtr(fileInfo, fileInfoPointer, false);
            trustData.pFile = fileInfoPointer;

            uint status = WinVerifyTrust(IntPtr.Zero, ref GenericVerifyV2, ref trustData);
            if (status != 0)
                throw new InvalidOperationException("Firefox の Authenticode 署名を検証できませんでした。WinVerifyTrust status=0x" + status.ToString("X8"));

            X509Certificate2 certificate = new X509Certificate2(
                X509Certificate.CreateFromSignedFile(filePath));
            if (certificate.Subject.IndexOf("CN=Mozilla Corporation", StringComparison.OrdinalIgnoreCase) < 0)
                throw new InvalidOperationException("Firefox の署名者が Mozilla Corporation ではありません: " + certificate.Subject);
        }
        finally
        {
            if (trustData.hWVTStateData != IntPtr.Zero)
            {
                trustData.dwStateAction = WTD_STATEACTION_CLOSE;
                WinVerifyTrust(IntPtr.Zero, ref GenericVerifyV2, ref trustData);
            }
            if (fileInfoPointer != IntPtr.Zero)
                Marshal.FreeHGlobal(fileInfoPointer);
            if (pathPointer != IntPtr.Zero)
                Marshal.FreeCoTaskMem(pathPointer);
        }
    }
}
