#!/usr/bin/luajit
local autocli = require("autocli")

local usage = [[
Usage: ./example.lua [option]...

-h, --help      print this help message
-o <file>       set output file to <file>
]]

local opts = autocli.parse_opts(usage, arg)

if opts["-h"] then
	io.stderr:write(usage)
	os.exit(0)
end

local outfile = opts["-o"] and assert(io.open(opts["-o"], "w")) or io.stdout
outfile:write("Hello, world!\n")

outfile:close()
