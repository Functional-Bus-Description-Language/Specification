== Static

The static functionality represents data, placed at the provider side, that shall never change.

The static functionality has following properties:

*`init-value`*` bit string (obligatory) {definitive}`
#pad(left: 1em)[
The init-value property defines the initial value of the static.
]

*`reset-value`*` bit string (None) {definitive}`
#pad(left: 1em)[
The reset-value property defines the value of the static after the reset.
If the reset-value is set, but a bus or block containing the static is not resettable (`reset = None`), then the compiler shall report an error.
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
