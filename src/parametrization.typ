#pagebreak()

= Parametrization

The FBDL provides the following four ways for description parametrization:
- constants,
- if statements,
- type definitions,
- type extending.


== Constant

The constant represents a constant value.
The value might be used in expression evaluations.
The following code presents a bus description with three functionalities, all having the same array dimensions and width.

#block(breakable: false)[
#pad(left: 1em)[
```fbd
main bus
  const ELEMENT_COUNT = 4
  const WIDTH = 8
  c [ELEMENT_COUNT]config; width = WIDTH
  m [ELEMENT_COUNT]mask; width = WIDTH
  s [ELEMENT_COUNT]status; width = WIDTH
```
]
]

Constants defined inside bus or block functionalities must be included in the generated code, both for the provider and for the requester.
This allows for having a single source of the constant value.

A constant can be defined in a single line in the single-line constant definition or as a part of the multi-constant definition.

#block(breakable: false)[
`single_constant_definition ::= `*`const`*` identifier = expression newline`

Examples of single constant definition:

#pad(left: 1em)[
```fbd
const WIDTH = 16
const FOO = 8 * BAR
const LIST = [1, 2, 3, 4, 5]
```
]
]

#block(breakable: false)[

`multi_constant_definition ::=` \
`  `*`const`*` newline` \
`  indent` \
`  identifier = expression newline` \
`  { identifier = expression newline }` \
`  dedent`

Examples of multi-constant definition:

#pad(left: 1em)[
```fbd
const
  WIDTH = 16
  FOO = 8 * BAR
  LIST = [1, 2, 3, 4, 5]
const
  ONE = 1
  TWO = ONE + 1
  THREE = TWO + 1
```
]
]


== If statement <if-statement>

An if statement selects which entries to include in a description at compile time.
It uses multiline syntax and may appear at the top level of a description or within a functionality body.
Each branch header is followed by a newline and a body indented by one level.
All branch headers in the same if statement shall have the same indentation.

#block(breakable: false)[
`if_statement ::=` \
`  `*`if`*` expression newline functionality_body` \
`  { `*`else if`*` expression newline functionality_body }` \
`  [ `*`else`*` newline functionality_body ]`
]

The compiler shall parse every branch header and body and check their syntax and indentation.
For these checks, a `declared_identifier` is recognized by its lexical form. Resolving it to a declaration is a semantic check.
The entries in a branch of a top-level if statement shall be constant definitions, type definitions, instantiations, or nested if statements.
This restriction applies recursively to branches of if statements nested directly in those bodies.
The compiler shall report a syntax error if a property assignment appears as a top-level entry, whether directly in the description or in a branch of a top-level if statement.
This rule applies even if the branch is not selected.

Before evaluating an if statement, the compiler shall evaluate the nonconditional entries already present in the enclosing scope whose dependencies are available, regardless of their position in the source.
Entries that depend on a declaration contributed by an if statement shall be evaluated after that declaration becomes available.

Within a source file, the compiler shall evaluate if statements in the same scope in the order they appear.
Across files in the same package, the compiler shall evaluate top-level if statements in the file analysis order defined in @package-system.
When a selected body contributes if statements to that scope, the compiler shall evaluate them at the position of the enclosing if statement.

The compiler shall evaluate the conditions in order, stopping at the first one that evaluates to `true` and selecting its body.
The compiler shall resolve names and check types only in conditions it evaluates. Each evaluated condition shall have type `bool`.
A condition that cannot be evaluated with the declarations available at that point shall cause a compiler error. For example, a condition that needs a declaration from its own body creates a circular dependency.
If all conditions evaluate to `false`, the compiler shall select the `else` body when present.
An if statement with no selected body contributes no entries.

The compiler shall perform semantic checks and elaborate entries only in the selected body.
These checks include resolving names, checking types, and evaluating and validating array lengths.
The compiler shall treat the selected entries as if they appeared directly in place of the if statement, applying the usual rules for that position, including the scope rules.
For example, an instantiation of an undefined type or an array with length zero is an error only if its branch is selected.

An if statement does not introduce a new scope.
The compiler shall report an error if a declaration contributed by the selected body redeclares an identifier in the scope containing the if statement or shadows a declaration visible there from an outer scope.
This rule applies regardless of source order and includes declarations contributed by other selected branches.

In the following example, the compiler shall report an error because the selected branch attempts to shadow the package constant `WIDTH` in the bus scope.

#block(breakable: false)[
#pad(left: 1em)[
```fbd
const WIDTH = 8
main bus
  const SIZE = WIDTH
  if true
    const WIDTH = 16
  cfg config; width = SIZE
```
]
]

#block(breakable: false)[
In the following example, the compiler evaluates `A` before the if statement. The condition evaluates to `true`, so the bus contains `cfg`.

#pad(left: 1em)[
```fbd
main bus
  if A
    cfg config
  const A = true
```
]
]

In the following example, the selected branch defines `SAMPLE_COUNT` in package scope.
All three branches may use the same identifier because only the selected branch contributes a declaration.
The main bus uses that constant as the length of the `samples` array.

#block(breakable: false)[
#pad(left: 1em)[
```fbd
const CAPTURE_MODE = 1
if CAPTURE_MODE == 0
  const SAMPLE_COUNT = 1
else if CAPTURE_MODE == 1
  const SAMPLE_COUNT = 16
else
  const SAMPLE_COUNT = 64

main bus
  samples [SAMPLE_COUNT]status
```
]
]


== Type definition

The type definition allows for defining custom functionalities.
Any custom functionality resolves to one of the built-in functionalities.
However, by defining custom functionality types it is possible to preset property values or to create easily parametrizable functionalities.
The former leads to shorter descriptions and helps to avoid duplication.

`type_definition ::= single_line_type_definition | multi_line_type_definition`

#block(breakable: false)[
`single_line_type_definition ::=` \
*`  type`* \
`  identifier` \
`  [ parameter_list ]` \
`  [ array_marker ]` \
`  declared_identifier | qualified identifier` \
`  [ argument_list ]` \
`  semicolon_and_property_assignments | newline`
]

#block(breakable: false)[
`multi_line_type_definition ::=` \
*`  type`* \
`  identifier` \
`  [ parameter_list ]` \
`  [ array_marker ]` \
`  declared_identifier | qualified identifier` \
`  [ argument_list ]` \
`  newline` \
`  functionality_body`
]

`parameter_list ::= `*`(`*` parameters `*`)`*

`parameters ::= parameter { `*`,`*` parameter }`

`parameter ::= identifier [ `*`=`*` expression ]`

Parameters in the parameter list might have default values, but parameters with the default values must prepend parameters without default values in the parameter list.

`argument_list ::= `*`(`*` arguments )`

`arguments ::= argument { `*`,`*` argument }`

`argument ::= [ declared_identifier = ] expression`

Arguments in the argument list may be prepended with the parameter name.
However, arguments with parameter names must prepend arguments without parameter names in the argument list.

#block(breakable: false)[
The below snippet presents examples of type definitions.

#pad(left: 1em)[
```fbd
# Single line type definition
type cfg_t(w = 10) config; width = w; reset-value = 1

# Multi line type definition
type blk_t(with_status = true, mask_count) block
  if with_status
    S status
  M [mask_count]mask

main bus
  reset = "Sync"

  type irq_t irq; clear = "On Read"
  i1 irq_t
  i2 irq_t

  c1 cfg_t
  c2 cfg_t(6)
  c3 cfg_t(w = 8)

  blk1 blk_t(mask_count = 7)
  blk2 blk_t(with_status = false, mask_count = 11)
```
]
]

The if statement adds `S` to `blk1`, where `with_status` defaults to `true`.
In `blk2`, `with_status` is `false`, so the statement contributes no status functionality.

== Type extending

The type extending allows extending any custom defined type, either by instantiation or by defining a new type.
This is mainly, but not only, useful when there are similar blocks with only slightly different set of functionalities.

#block(breakable: false)[
Example:

#pad(left: 1em)[
```fbd
type blk_common_t block
  c1 config
  m1 mask
  s1 status
main bus
  blk_c blk_common_t
    c2 config
  blk_m blk_common_t
    m2 mask
  blk_s blk_common_t
    s2 status
```
]
]

This description is equivalent to the following description:

#block(breakable: false)[
#pad(left: 1em)[
```fbd
type blk_common_t block
  c1 config
  m1 mask
  s1 status
type blk_c_t blk_common_t
  c2 config
type blk_m_t blk_common_t
  m2 mask
type blk_s_t blk_common_t
  s2 status
main bus
  blk_c blk_c_t
  blk_m blk_m_t
  blk_s blk_s_t
```
]
]

The type nesting has no depth limit.
However, no property already set in one of the ancestor types can be overwritten.
Also no symbol identifier defined in one of the ancestor types can be redefined.
