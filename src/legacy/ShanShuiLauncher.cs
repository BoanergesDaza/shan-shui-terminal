using System;
using System.Diagnostics;
using System.IO;
using System.IO.Compression;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Text;

[assembly: AssemblyTitle("Instalador Shan Shui para Windows Terminal")]
[assembly: AssemblyDescription("Instala la configuración Shan Shui del usuario.")]
[assembly: AssemblyProduct("Shan Shui")]
[assembly: AssemblyVersion("1.2.0.0")]

internal static class ShanShuiLauncher
{
    [DllImport("kernel32.dll")]
    private static extern uint GetConsoleProcessList(uint[] processes, uint count);

    private static int Main(string[] args)
    {
        Console.OutputEncoding = new UTF8Encoding(false);
        bool verify = args.Length == 1 && args[0] == "--verify";
        if (args.Length != 0 && !verify)
        {
            Console.Error.WriteLine("Uso: Instalar-ShanShui.exe [--verify]");
            return 2;
        }

        string tempRoot = Path.GetFullPath(Path.GetTempPath());
        string staging = Path.Combine(tempRoot, "ShanShui-" + Guid.NewGuid().ToString("N"));
        try
        {
            Directory.CreateDirectory(staging);
            using (Stream resource = Assembly.GetExecutingAssembly().GetManifestResourceStream("ShanShui.Payload"))
            {
                if (resource == null) throw new InvalidDataException("Faltan los archivos del instalador.");
                using (var archive = new ZipArchive(resource, ZipArchiveMode.Read))
                {
                    foreach (ZipArchiveEntry file in archive.Entries)
                    {
                        if (file.FullName != file.Name || file.Name.Length == 0)
                            throw new InvalidDataException("Ruta inesperada dentro del instalador.");
                        file.ExtractToFile(Path.Combine(staging, file.Name));
                    }
                }
            }

            string script = Path.Combine(staging, "Preparar-ShanShui.ps1");
            string powershell = Path.Combine(Environment.SystemDirectory, @"WindowsPowerShell\v1.0\powershell.exe");
            var start = new ProcessStartInfo
            {
                FileName = powershell,
                Arguments = "-NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -File \"" + script + "\"" + (verify ? " -Verify" : ""),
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
        catch (Exception error)
        {
            Console.Error.WriteLine("No se pudo instalar Shan Shui: " + error.Message);
            return 1;
        }
        finally
        {
            if (Path.GetDirectoryName(Path.GetFullPath(staging)) == tempRoot.TrimEnd(Path.DirectorySeparatorChar)
                && Directory.Exists(staging))
            {
                try { Directory.Delete(staging, true); }
                catch (IOException) { }
                catch (UnauthorizedAccessException) { }
            }
            if (!verify && !Console.IsInputRedirected && GetConsoleProcessList(new uint[2], 2) == 1)
            {
                Console.WriteLine();
                Console.Write("Presiona Enter para cerrar. ");
                Console.ReadLine();
            }
        }
    }
}
