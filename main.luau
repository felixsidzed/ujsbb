--!optimize 2

const ujsbb = require(".")
const fs = (require)("@merry/fs")
const serde = (require)("@merry/serde")

local data = ujsbb(fs.readFile("input.luau"))
for _, v in data do
	v.DATA = serde.encode("json", v.DATA)
	v.DATA = (v :: any).DATA:gsub("\"Prop\":{}", "\"Prop\":[]"):gsub("\"Req\":{}", "\"Req\":[]")
end

print(serde.encode("base64", serde.compress("zstd", serde.encode("json", data))))
