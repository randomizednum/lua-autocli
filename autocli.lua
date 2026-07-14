--[[
Basically, the idea is to deduce how to parse options from the usage string. In this case, a "usage string" consists of precisely the following, in this exact order:

* A line that begins with "Usage: " immediately followed by the name of the utility and then by a sequence of space-separated words,
* Possibly some empty lines,
* A sequence of option descriptions. Each option description is a comma-separated list of options, followed by whitespace and arbitrary text. An option is a "-" followed by letters or other "-"s, possibly followed by an argument. An argument is seperated from an option with whitespace and is of the form "<xyz>" where xyz is any text that does not contain a "-".

]]

local cli = {}

--Assumption-based parsing of option descriptions. Emphasis on "assumption-based".
function cli.parse_usage_opt_desc(spec)
	local args = {}

	for line in spec:gmatch("[^\n]+") do
		local arg_spec = {
			takes_arg = false,
			name = nil
		}

		local parsing --Position indicator

		for i = 1, #line do
			local c = line:sub(i, i)
			if parsing then
				if c:match("^[,%s]$") then
					local alias = line:sub(parsing, i-1)
					if not arg_spec.name then
						arg_spec.name = alias
					end

					args[alias] = arg_spec
					parsing = nil
				end
			elseif not c:match("^%s$") then
				if c == "-" then
					parsing = i
				elseif c == "<" then
					arg_spec.takes_arg = true
				else
					break
				end
			end
		end
	end

	return args
end

function cli.parse_usage_args(spec)
	local args_t = {}

	local args = spec:match("Usage:%s+[^%s]+%s+(.+)")
	for arg in args:gmatch("[^%s]+") do
		if not arg:match("^%[.-%]%.+$") then
			table.insert(args_t, arg)
		end
	end

	return args_t
end

function cli.parse_opts(usage, arg)
	local args_s, opt_desc_s = usage:match("^(.-)\n+(.+)$")

	local expected_args = cli.parse_usage_args(args_s)
	local opt_desc = cli.parse_usage_opt_desc(opt_desc_s)

	local opts = {}

	--Holds the next index in expected_args that has not been filled yet.
	local next_arg = 1

	local i = 1
	while i <= #arg do
		local v = arg[i]
		local opt = opt_desc[v]
		if not opt then
			if next_arg <= #expected_args then
				opts[ expected_args[next_arg] ] = v
				next_arg = next_arg + 1
			elseif opt:match("^%-") then
				io.stderr:write("unrecognized option ", v, "\n")
				os.exit(1)
			else
				io.stderr:write(usage)
				os.exit(1)
			end
		elseif opt.takes_arg then
			if i == #arg then
				io.stderr:write("missing argument to ", v, "\n")
				os.exit(1)
			end

			i = i + 1
			opts[opt.name] = arg[i]
		else
			--For options that don't take an argument, store the index at which the option occurs.
			opts[opt.name] = i
		end

		i = i + 1
	end

	if next_arg <= #expected_args then
		io.stderr:write("missing argument ", expected_args[next_arg], "\n")
		os.exit(1)
	end

	return opts
end

return cli
