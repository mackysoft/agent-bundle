using ConsoleAppFramework;
using MackySoft.AgentDistribution.ConsoleAppFramework;
using MackySoft.AgentDistribution.Hosting.Composition;
using MackySoft.FileSystem;
using Microsoft.Extensions.DependencyInjection;

// ConsoleAppFramework otherwise prints help and exits successfully for removed commands.
if (args is ["agents", ..])
{
    Console.Error.WriteLine("AgentBundle 9 removed custom agents. Use 8.0.9 to uninstall previously managed agents.");
    return 1;
}

var services = new ServiceCollection();
services.AddAgentDistributionCommandRuntime(options =>
{
    options.ProductName = "AgentBundle";
    options.PackageBaseDirectory = AbsolutePath.Parse(AppContext.BaseDirectory);
});

using var provider = services.BuildServiceProvider();
ConsoleApp.ServiceProvider = provider;
var app = ConsoleApp.Create();
app.Add<SkillListCommand>("skills");
app.Add<SkillExportCommand>("skills");
app.Add<SkillInstallCommand>("skills");
app.Add<SkillUpdateCommand>("skills");
app.Add<SkillUninstallCommand>("skills");
app.Add<SkillPruneCommand>("skills");
app.Add<SkillDoctorCommand>("skills");
await app.RunAsync(args, disposeServiceProvider: false);
return Environment.ExitCode;
