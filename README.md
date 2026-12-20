# maki-index-objc

Objective-C index support for [maki](https://github.com/maki). It adds a compact
skeleton for `.m`, `.mm`, and `.h` files, including classes, protocols, methods,
properties, C functions, typedefs, enums, and preprocessor directives.

## Install

Add the package to `~/.config/maki/init.lua`:

```lua
maki.pack.add({
  {
    name = "maki-index-objc",
    src = "https://github.com/clee/maki-index-objc",
    version = "main",
  },
})
```

Then run `/reload` and approve the requested `fs_read` and `run` permissions.
To check the package, run:

```sh
maki index path/to/File.m
```

## What it indexes

- `@interface` and `@implementation` declarations
- `@protocol` declarations
- Instance and class methods
- Properties and compatibility aliases
- C functions, structs, enums, typedefs, macros, and imports

## License

MIT. The bundled `tree-sitter-objc` grammar is also MIT licensed. See
`parser/objc.LICENSE`.
