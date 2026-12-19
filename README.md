# maki-index-objc

Objective-C index support for [maki](https://github.com/maki). Adds a compact
skeleton of `.m`, `.mm`, and `.h` files: classes, protocols, methods,
properties, C functions, typedefs, enums, and preprocessor directives.

## Install

```lua
-- in ~/.config/maki/init.lua
maki.pack.add({ { name = "maki-index-objc", src = "git@git.clee.sh:clee/maki-index-objc" } })
```

Then `/reload`.

## What it indexes

- `@interface Class : Superclass` / `@implementation Class` → classes and impls
- `@protocol Proto` → traits
- `- (ret)method` / `+ (ret)method` → instance and class methods
- `@property (...) Type name;` → fields
- `@compatibility_alias Alias = Class;` → type aliases
- C constructs: functions, structs, enums, typedefs, `#define`, `#import`
- `@import Module.SubModule;` → imports

## License

MIT. Ships the `tree-sitter-objc` grammar (MIT) compiled to Wasm.
