== Static

The static functionality represents data, placed at the provider side, that shall never change.

The static functionality has following properties:

*`init-value`*` bit string (obligatory) {definitive}`
#pad(left: 1em)[
The init-value property defines the initial value of the static.
]

*`width`*` integer [> 0] (bus width) {definitive}`
#pad(left: 1em)[
The width property defines the bit width of the static.
]

#block(breakable: false)[
A static can store a version number, a bus identifier or a bus generation timestamp.
The following example defines an 8-bit bus identifier.

#pad(left: 1em)[
```fbd
Bus_Id static
  width = 8
  init-value = 0x13
```
]
]
