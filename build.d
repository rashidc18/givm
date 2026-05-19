import std.stdio;
import std.process;
import core.stdc.stdlib : exit;

const string GIVM = "givm";
const string GIASM = "giasm";
const string GIDISASM = "gidisasm";
const string[] ALL = [GIVM, GIASM, GIDISASM];

void usage()
{
  writeln("Usage: rdmd build.d <options>");
  writeln("Options:");
  writeln("  --help      Show this message.");
  writeln("  givm        Build VM.");
  writeln("  giasm       Build Assembler.");
  writeln("  gidisasm    Build Disassembler.");
}

int cmd(string cmdType, int cmdIndex, ulong cmdsLength, string[] cmds)
{
  writef("[%s %d/%d] ", cmdType, cmdIndex, cmdsLength);
  foreach (cmd; cmds) {
    writef("%s ", cmd);
  }
  write("\n");

  auto pid = spawnProcess(cmds);
  return wait(pid);
}

int build(int cmdIndex, ulong cmdsLength, string path)
{
  return cmd("BUILD", cmdIndex, cmdsLength, ["dmd", "src/" ~ path ~ "/main.d", "-of=" ~ path]);
}

string[] parseOptions(string[] args)
{
  string[] options;
  for (int i = 1; i < args.length; i++) {
    string arg = args[i];

    switch (arg) {
      case GIVM:
      case GIASM:
      case GIDISASM:
        options ~= arg;
        break;

      case "--help":
        usage();
        exit(0);

      default:
        writefln("unknown option '%s'", arg);
        usage();
        exit(1);
    }
  }

  if (options.length == 0)
    options = cast(string[]) ALL;

  return options;
}

int main(string[] args)
{

  string[] options = parseOptions(args);

  int index = 1;
  foreach (option; options) {
    int r = build(index++, options.length, option);
    if (r != 0)
      return r;
  }

  writeln("Success!");
  return 0;
}

