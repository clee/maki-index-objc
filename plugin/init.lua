-- maki-index-objc: Objective-C index support for maki.
--
-- Registers the objc tree-sitter grammar and adds an index spec layer so
-- `.m`, `.mm`, and `.h` files get a compact skeleton (classes, protocols,
-- methods, properties, C functions, typedefs, etc.).

local function layer(prev, file)
  local specs, err = prev(file)
  specs = specs or { err }
  local ext = file.ext
  if ext == "m" or ext == "mm" or ext == "h" then
    -- Load the grammar on first use, then add our spec.
    local ok, add_err = maki.treesitter.language.add("objc")
    if not ok then
      table.insert(specs, add_err)
    else
      table.insert(specs, function(U)
        local spec = require("objc")(U)
        spec.version, spec.parser = 1, "objc"
        return spec
      end)
    end
  end
  return specs
end

maki.api.set_slot("index.languages", layer)
