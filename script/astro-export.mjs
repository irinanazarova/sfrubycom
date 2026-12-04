import path from "node:path"
import { pathToFileURL } from "node:url"

const [file, exportName] = process.argv.slice(2)
const module = await import(pathToFileURL(path.resolve(file)).href)

if (!(exportName in module)) {
  console.error(`${file} has no export named ${exportName}`)
  process.exit(1)
}

const value = module[exportName]
process.stdout.write(JSON.stringify(typeof value === "function" ? value() : value))
