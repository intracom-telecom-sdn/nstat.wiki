## Markdown is WYSIWYG
The phisolophy of Markdown is that the unrendered text should be visually
similar to the rendered output. So take care and don't pollute the 
Markdown file with non-WYSIWYG content (e.g. comments in HTML).

## Line width
__80 chars__, so that the text can be readable

## Paragraphs
Leave a single empty line to start a new paragraph. 

This is a new paragraph. 

## Headings
Use `#`s:
- Level 1 heading: `# Heading 1`
- Level 2 heading: `## Heading 2`
- Level 3 heading: `### Heading 3`
- etc

## Bold text
`__text in bold__` yields __text in bold__

## Italics text
`_text in italics_` yields _text in italics_

## Bulleted lists
Use simple dashes for bullets.

```
- Item 1
- Item 2
- Item 3
```

yields:

- Item 1
- Item 2
- Item 3

## Numbered lists
```
1. Item A
2. Item B
3. Item C
```

yields:

1. Item A
2. Item B
3. Item C


## Nested lists
__3 space identation__ should be added for every nesting level. All levels
should be vertically aligned.

```
- Item 1.
  Continuation of Item 1 should be aligned vertically.
  Another continuation vertically aligned.
- Item 2
   - Item 2.A (idented by 3 spaces)
     Continuation of Item 2.A should also be aligned.
   - Item 2.B
- Item 3
```

yields:

- Item 1.
  Continuation of Item 1 should be aligned vertically.
  Another continuation vertically aligned.
- Item 2
   - Item 2.A (indented by 3 spaces)
     Continuation of Item 2.A should also be aligned.
   - Item 2.B
- Item 3


## Tables

Vertically align columns to the widest one.
Leave __1 char__ space after and before the column separator (`|`).

```
| Column A      | Column B      |
|---------------|---------------|
| Row 1         | Row 1         |
| Row 2 foo     | Row 2 foo     |
| Row 3 foo bar | Row 3 foo bar |
```

yields:

| Column A      | Column B      |
|---------------|---------------|
| Row 1         | Row 1         |
| Row 2 foo     | Row 2 foo     |
| Row 3 foo bar | Row 3 foo bar |


_Don't do this:_

```
| Column A | Column B |
|---------------|---------------|
| Row 1 | Row 1 |
| Row 2 foo | Row 2 foo |
| Row 3 foo bar | Row 3 foo bar |
```

You should respect the WYSIWYG philosophy of Markdown. 


## Inline code

Wrap inline snippets of code with single backtick quotes: `foo`

## Code blocks

Use fences ``` to block in multiple lines of code. Specifying the code language
to perform proper syntax highlighting:

```python
x=1
y=2
```

## Images

Put captions in double quotes as follows:

```
![Minion](http://octodex.github.com/images/minion.png "Image caption")
```

yields:

![Minion](http://octodex.github.com/images/minion.png)


## Links

```
[NSTAT github](https://github.com/intracom-telecom/nstat)
```

yields:

[NSTAT github](https://github.com/intracom-telecom/nstat)