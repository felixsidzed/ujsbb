--!optimize 2

const ujsbb = require(".")
const fs = (require)("@lune/fs")
const serde = (require)("@lune/serde")

const process = (require)("@lune/process")

local data = ujsbb(fs.readFile("input.luau"))

local result = process.exec("py", { "fuckasslune.py", serde.encode("json", data) })
assert(result.ok, result.stderr)
print(result.stdout)
