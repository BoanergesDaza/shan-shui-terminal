using System;
using System.Diagnostics;
using System.IO;
using System.IO.Compression;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Text;

[assembly: AssemblyTitle("Shan Shui Terminal Setup")]
[assembly: AssemblyProduct("Shan Shui Terminal")]
[assembly: AssemblyVersion("2.0.0.0")]
[assembly: AssemblyInformationalVersion("2.0.0-preview")]

internal static class Launcher
{
    [DllImport("kernel32.dll")]
    private static extern uint GetConsoleProcessList(uint[] processes, uint count);

    private static int Main(string[] args)
    {
        Console.OutputEncoding = new UTF8Encoding(false);
        bool menu = args.Length == 0 && !Console.IsInputRedirected;
        try
        {
            string options;
            if (menu)
            {
                Console.WriteLine("Shan Shui Terminal Setup");
                Console.WriteLine("Both themes will be installed in Windows Terminal.");
                Console.WriteLine("Choose the default palette for Windows Terminal and Zed.");
                Console.WriteLine("  1. Stone   Gray, white, and graphite");
                Console.WriteLine("  2. Clay    Terracotta and fired clay");
                Console.WriteLine("  Q. Exit");
                while (true)
                {
                    Console.Write("Select 1, 2, or Q: ");
                    string choice = Console.ReadLine();
                    if (choice == null || choice.Trim().Equals("Q", StringComparison.OrdinalIgnoreCase))
                        return 0;
                    if (choice.Trim() == "1" || choice.Trim() == "2")
                    {
                        options = choice.Trim() == "1" ? "-Palette Stone" : "-Palette Clay";
                        break;
                    }
                }
            }
            else if (args.Length == 1 && args[0].Equals("--stone", StringComparison.OrdinalIgnoreCase))
                options = "-Palette Stone";
            else if (args.Length == 1 && args[0].Equals("--clay", StringComparison.OrdinalIgnoreCase))
                options = "-Palette Clay";
            else if (args.Length == 1 && args[0].Equals("--verify", StringComparison.OrdinalIgnoreCase))
                options = "-Verify";
            else
            {
                Console.WriteLine("Usage: ShanShuiTerminal-Setup.exe [--stone | --clay | --verify]");
                return args.Length == 1 && args[0] == "--help" ? 0 : 2;
            }

            return RunInstall(options);
        }
        catch (Exception error)
        {
            Console.Error.WriteLine("Shan Shui setup failed: " + error.Message);
            return 1;
        }
        finally
        {
            if (menu && GetConsoleProcessList(new uint[2], 2) == 1)
            {
                Console.Write("Press Enter to close. ");
                Console.ReadLine();
            }
        }
    }

    private static int RunInstall(string options)
    {
        string staging = Path.Combine(Path.GetTempPath(), "ShanShui-" + Guid.NewGuid().ToString("N"));
        Directory.CreateDirectory(staging);
        try
        {
            using (Stream stream = Assembly.GetExecutingAssembly().GetManifestResourceStream("ShanShui.Preview"))
            {
                if (stream == null)
                    throw new InvalidDataException("The installer payload is missing.");
                using (var archive = new ZipArchive(stream, ZipArchiveMode.Read))
                    archive.ExtractToDirectory(staging);
            }

            var start = new ProcessStartInfo
            {
                FileName = Path.Combine(Environment.SystemDirectory, @"WindowsPowerShell\v1.0\powershell.exe"),
                Arguments = "-NoLogo -NoProfile -ExecutionPolicy Bypass -File \"" +
                    Path.Combine(staging, @"preview\Prepare.ps1") + "\" " + options,
                UseShellExecute = false,
                WorkingDirectory = staging
            };
            start.EnvironmentVariables.Remove("PSModulePath");
            using (var process = Process.Start(start))
            {
                process.WaitForExit();
                return process.ExitCode;
            }
        }
        finally
        {
            try { Directory.Delete(staging, true); }
            catch (IOException) { }
            catch (UnauthorizedAccessException) { }
        }
    }
}
