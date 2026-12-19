return function(_U)
  local FUNCTION = "(function_declarator declarator: (_) @name parameters: (_) @context)"
  local POINTER = '(pointer_declarator "*" @context declarator: %s)'
  local SIGNATURE = ("type: (_)? @context declarator: [ %s %s %s %s ]"):format(
    FUNCTION,
    POINTER:format(FUNCTION),
    POINTER:format(POINTER:format(FUNCTION)),
    POINTER:format(POINTER:format(POINTER:format(FUNCTION)))
  )
  local FIELD = '(field_declaration [_ (ERROR)] @context (#not-eq? @context ";")) @definition.field'
  local BODIES = {
    ("(struct_specifier body: (field_declaration_list %s))"):format(FIELD),
    ("(union_specifier body: (field_declaration_list %s))"):format(FIELD),
    '(enum_specifier body: (enumerator_list (enumerator name: (_) @name) @definition.variant) (#set! kept "true"))',
  }
  local TYPEDEF_BODIES = {}
  for i, body in ipairs(BODIES) do
    TYPEDEF_BODIES[i] = ("(type_definition type: %s)"):format(body)
  end

  -- A method's selector is split across identifiers and method_parameter nodes.
  -- Capture the first identifier as @name and the rest as @context so the
  -- skeleton shows the full selector.
  local METHOD_SIG = [[
    ["+" "-"] @context (method_type)? @context
    . (identifier) @name (method_parameter)* @context
    (identifier)* @context
  ]]

  return {
    import_separator = ".",
    scopes = { preproc_ifdef = true, preproc_if = true, linkage_specification = true, declaration_list = true },

    import_paths = function(text)
      -- `@import Foundation.Network;` — strip the directive and semicolon,
      -- then split the dotted module path.
      local cleaned = text:gsub("^@import%s*", ""):gsub(";%s*$", "")
      local path = {}
      for part in cleaned:gmatch("[^.]+") do
        path[#path + 1] = part
      end
      return { path }
    end,

    query = ([[
      ((comment) @doc (#match? @doc "^(/\\*\\*|///)"))

      (preproc_include path: (_) @path) @import
      (module_import) @import @path

      (preproc_def name: (_) @name value: (_)? @context.short (#set! short "40")) @definition.constant
      (preproc_function_def name: (_) @name parameters: (_) @context) @definition.macro

      (function_definition %s) @definition.function
      (declaration %s) @definition.function

      (class_interface "@interface" @context . (identifier) @name superclass: (_)? @context category: (_)? @context) @definition.class
      (class_implementation "@implementation" @context . (identifier) @name superclass: (_)? @context category: (_)? @context) @definition.impl
      (class_declaration "@" @context "class" @context . (identifier) @name) @definition.type

      (protocol_declaration "@protocol" @context . (identifier) @name protocol_reference_list: (_)? @context) @definition.trait
      (protocol_forward_declaration "@protocol" @context . (identifier) @name) @definition.trait

      (property_declaration "@property" @context (struct_declaration (struct_declarator declarator: (identifier) @name)) @context) @definition.field
      (property_declaration "@property" @context (struct_declaration (struct_declarator declarator: (pointer_declarator declarator: (identifier) @name))) @context) @definition.field

      (method_declaration %s) @definition.method
      (method_definition %s body: (_)) @definition.method

      (compatibility_alias_declaration "@compatibility_alias" @context class: (identifier) @context alias: (identifier) @name) @definition.type

      (struct_specifier "struct" @context name: (_)? @name) @definition.type
      (union_specifier "union" @context name: (_)? @name) @definition.type
      (enum_specifier "enum" @context name: (_)? @name) @definition.type
      %s

      (type_definition "typedef" @context
        type: [
          (struct_specifier "struct" @context name: (_)? @context body: (_))
          (union_specifier "union" @context name: (_)? @context body: (_))
          (enum_specifier "enum" @context name: (_)? @context body: (_))
        ]
        [declarator: (_) ","] @name) @definition.type
      (type_definition type: [
        (struct_specifier "struct" @context name: (_) @name !body)
        (union_specifier "union" @context name: (_) @name !body)
        (enum_specifier "enum" @context name: (_) @name !body)
      ] @definition.type)
      (type_definition "typedef" @context
        type: [(primitive_type) (sized_type_specifier) (type_identifier) (macro_type_specifier)] @context
        [declarator: (_) ","] @name) @definition.type
      %s
    ]]):format(SIGNATURE, SIGNATURE, METHOD_SIG, METHOD_SIG, table.concat(BODIES, "\n"), table.concat(TYPEDEF_BODIES, "\n")),
  }
end
