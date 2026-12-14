using Mono.Cecil;

if (args.Length != 2)
    throw new ArgumentException("Usage: Publicize <managed-directory> <output-directory>");
var input = Path.GetFullPath(args[0]);
var output = Path.GetFullPath(args[1]);
if (input == output) throw new ArgumentException("Use a separate output directory.");
Directory.CreateDirectory(output);
using var resolver = new DefaultAssemblyResolver();
resolver.AddSearchDirectory(input);
foreach (var name in new[] { "assembly_valheim", "assembly_utils", "assembly_guiutils" })
{
    using var assembly = AssemblyDefinition.ReadAssembly(Path.Combine(input, name + ".dll"),
        new ReaderParameters { AssemblyResolver = resolver });
    foreach (var type in assembly.MainModule.Types) Publicize(type);
    assembly.Write(Path.Combine(output, name + "_publicized.dll"));
    Console.WriteLine("Publicized " + name);
}

static void Publicize(TypeDefinition type)
{
    if (type.IsNested) type.IsNestedPublic = true;
    else type.IsPublic = true;
    foreach (var field in type.Fields) field.IsPublic = true;
    foreach (var method in type.Methods) method.IsPublic = true;
    foreach (var nested in type.NestedTypes) Publicize(nested);
}
