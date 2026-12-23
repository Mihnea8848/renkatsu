<!-- Made from crates/rk-script/src/reference.txt by its test docs.rs. Change it there. -->

# Text tags

What can be written in curly brackets inside a line. The Story panel shows the same texts while you write.

## `b`

```text
{b}words{/b}
```

Bold.

## `i`

```text
{i}words{/i}
```

Italic.

## `u`

```text
{u}words{/u}
```

Underlined.

## `s`

```text
{s}words{/s}
```

Struck through.

## `color`

```text
{color=#f08d00}words{/color}
```

Another colour.

## `outlinecolor`

```text
{outlinecolor=#000}words{/outlinecolor}
```

Another colour for the lines around the letters.

## `size`

```text
{size=+8}words{/size}
```

Larger or smaller letters: {size=40}, {size=+8} or {size=*1.5}.

## `font`

```text
{font=file.ttf}words{/font}
```

A font file in the Story folder.

## `alpha`

```text
{alpha=0.5}words{/alpha}
```

How solid the letters are, from 0 to 1.

## `k`

```text
{k=2}words{/k}
```

More or less room between the letters.

## `plain`

```text
{plain}words{/plain}
```

Without bold, italic and lines.

## `cps`

```text
{cps=20}words{/cps}
```

How many letters show in a second. {cps=*2} is twice as fast.

## `w`

```text
{w}
```

Waits for a click in the middle of a line. {w=1.0} waits a second.

## `p`

```text
{p}
```

Waits for a click, then goes on in a new line. {p=1.0} waits a second.

## `nw`

```text
{nw}
```

Goes on to the next line without a click.

## `fast`

```text
{fast}
```

Everything before it shows at once.

## `space`

```text
{space=30}
```

Leaves room, in pixels.

## `vspace`

```text
{vspace=30}
```

A new line with room above it, in pixels.

## `a`

```text
{a=address}words{/a}
```

A link: to a label, a web page or an action.

## `image`

```text
{image=file.png}
```

A picture in the line.

> The game does not show it yet.

## `rb`, `rt`

```text
{rb}words{/rb}{rt}reading{/rt}
```

Small letters above the words.

## `alt`, `noalt`

```text
{alt}words{/alt}
```

Words only for players who listen to the text, or only for those who read it.
