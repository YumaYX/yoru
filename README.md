# Yoru

A small Ruby gem for marking discarded entries and filling the blanks in string arrays and parent/child (PAC) arrays.

## Overview

Yoru works on two shapes of data:

- Arrays of strings
- Arrays of `Yoru::ParentAndChild` (PAC) objects

Both use the same two-step algorithm: **mark discarded entries**, then **fill the resulting blanks** with new entries.

`Yoru::Sequence` provides pure functions (inputs are not mutated). `Yoru::Machine` provides a mutable, chainable wrapper for string arrays.

## Requirements

- Ruby >= 3.2.0

## Core algorithm

Yoru performs two steps in order: **mark** and **fill**.

### Overview

Treat the sequence as a list of slots and apply two passes:

```text
mark(sequence, reg):
  for each slot:
    if slot matches reg -> blank
    else                -> keep

fill(marked, new entries):
  for each blank, left to right:
    take the next new entry
  if new entries remain -> append them at the end
```

The match target and the blank value depend on the data shape: string arrays match each element and use `''`; PAC arrays match `pac.parent` and use `nil`.

### 1. Mark

Entries that match the pattern are replaced with a blank.

- String arrays: each element itself is checked. A match becomes `''`.
- PAC arrays: only `pac.parent` is checked. A match becomes `nil`.

Elements that do not match are kept as they are.

### 2. Fill

The blanks created by mark are filled from **left to right** with the new entries.

- Take one new entry for each blank, in order.
- If the new entries run out, the remaining blanks stay blank.
- If new entries are left over after every blank is filled, append them to the end.

The blank value depends on the data shape:

| | String arrays | PAC arrays |
|---|---|---|
| Match target | each element | `pac.parent` only |
| Blank | `''` | `nil` |
| Unfilled blank | stays `''` | stays `nil` |
| Leftover new entries | appended | appended |

For string arrays, a `nil` produced by running out of `new_arr` is converted to `''`.

### Step-by-step example

```text
input:        [ A1, A2, B1, A3 ]
reg:          /^A/
new entries:  [ C1, C2 ]

1. mark:
   A1, A2, A3 match -> blank
   B1 does not match -> keep

   [ "", "", B1, "" ]
        ^   ^      ^
      slot slot   slot

2. fill:
   C1 -> first blank
   C2 -> second blank
   third blank: no entry left -> stays ""

   [ C1, C2, B1, "" ]
```

If there are more new entries than blanks, the extra ones are appended:

```text
input:        [ A1, B1 ]
reg:          /^A/
new entries:  [ C1, C2 ]

mark:  [ "", B1 ]
fill:  [ C1, B1, C2 ]
                  ^^^^ C2 is appended after the last position
```

The same rules apply to PAC arrays, except the pattern is compared with `pac.parent` and the blank is `nil`:

```text
input PACs:    [ A1(A1-1), A2(A2-1) ]
reg:           /A1/
new PACs:      [ A3(A3-1) ]

mark:  [ nil,        A2(A2-1) ]
fill:  [ A3(A3-1),   A2(A2-1) ]
```

## String arrays

`Yoru::Sequence.process` runs mark and fill in one call:

```ruby
Yoru::Sequence.process(%w[A1 A2 B1 A3], /^A/, %w[C1 C2])
# => ["C1", "C2", "B1", ""]
```

- `A1`, `A2`, and `A3` are marked as blanks.
- `C1` and `C2` fill the first two blanks.
- `B1` is left as is.
- The last blank is not filled because `new_arr` ran out, so it stays `""`.

The individual operations are also available:

```ruby
table = %w[A1 A2 B1 A3]

marked = Yoru::Sequence.mark_as_discarded(table, /^A/)
# => ["", "", "B1", ""]

filled = Yoru::Sequence.fill_blanks(marked, %w[C1 C2])
# => ["C1", "C2", "B1", ""]
```

`Yoru::Machine` is the mutable, chainable version:

```ruby
machine = Yoru::Machine.new(%w[A1 B1 A2])
machine.mark_as_discarded(/^A/).fill_blanks(%w[C1])
machine.table
# => ["C1", "B1", ""]
```

## PAC arrays

### ParentAndChild structure

`Yoru::ParentAndChild` is a small container for a parent and its children:

| Member | Kind | Description |
|---|---|---|
| `#parent` | reader | The parent object (usually a string) |
| `#children` | accessor | Array of child objects (initially empty) |
| `#add_child(*child)` | method | Appends children; nested arrays are flattened |
| `#family` | method | Returns `[parent, *children]` |

```ruby
pac = Yoru::ParentAndChild.new('A1')
pac.add_child('A1-1', 'A1-2')

pac.parent   # => "A1"
pac.children # => ["A1-1", "A1-2"]
pac.family   # => ["A1", "A1-1", "A1-2"]
```

`String#to_pacs` groups lines into PAC objects. A line matching the pattern starts a new parent; the following non-matching lines become its children:

```ruby
pacs = "A1\nA1-1\nA2\nA2-1".to_pacs(/^A\d+$/)

pacs.map(&:family)
# => [["A1", "A1-1"], ["A2", "A2-1"]]
```

`Yoru::Sequence.process_pacs` matches the pattern against `pac.parent` only:

```ruby
new_pacs = [Yoru::ParentAndChild.new('A3')]

Yoru::Sequence.process_pacs(pacs, /A1/, new_pacs)
      .map { |pac| pac&.parent }
# => ["A3", "A2"]
```

When there are not enough new PACs, the remaining slots stay `nil`:

```ruby
Yoru::Sequence.process_pacs(pacs, /A/, []).map { |pac| pac&.parent }
# => [nil, nil]
```

## Notes

- `Yoru::Sequence` does not mutate its inputs; it returns new arrays.
- `Yoru::Machine` updates its own `#table`.
- PAC matching uses only `pac.parent`, so the pattern does not need `-`.
- Blank representation differs: `''` for string arrays, `nil` for PAC arrays.

## 日本語

文字列配列と PAC（Parent and Child）配列に対して、「破棄 → 空欄埋め」を行う小さな Ruby ジェムです。

`Yoru::Sequence` は入力を変更しない純粋関数を提供します。`Yoru::Machine` は文字列配列を扱う、状態を保持するチェーン可能なラッパーです。

### 動作環境

- Ruby >= 3.2.0

### アルゴリズム

Yoru は **mark** と **fill** の2ステップをこの順で行います。

#### 概要

配列を「スロットの並び」とみなし、2回の走査で処理します。

```text
mark(配列, 正規表現):
  各スロットについて:
    正規表現に一致 -> 空欄にする
    一致しない     -> そのまま残す

fill(空欄を含む配列, 新しい要素):
  空欄を左から順に:
    新しい要素を1つずつ入れる
  新しい要素が余ったら -> 末尾に追加する
```

一致対象と空欄の値はデータの形で異なります。文字列配列は各要素を判定して `''`、PAC配列は `pac.parent` を判定して `nil` を使います。

#### 1. mark

パターンに一致する要素を空欄に置き換えます。

- 文字列配列: 各要素そのものを判定する。一致したら `''` にする
- PAC配列: `pac.parent` だけを判定する。一致したら `nil` にする

一致しない要素はそのまま残します。

#### 2. fill

mark でできた空欄を、新しい要素で**左から順に**埋めます。

- 空欄1つにつき、新しい要素を1つ順番に使う
- 新しい要素が足りなくなったら、残りの空欄は空欄のまま
- 空欄をすべて埋めても新しい要素が余ったら、末尾に追加する

空欄の表し方はデータの形で異なります。

| | 文字列配列 | PAC配列 |
|---|---|---|
| 一致対象 | 各要素 | `pac.parent` のみ |
| 空欄 | `''` | `nil` |
| 埋められない空欄 | `''` のまま | `nil` のまま |
| 余った新しい要素 | 末尾に追加 | 末尾に追加 |

文字列配列では、`new_arr` が足りないときに発生する `nil` は `''` に変換されます。

#### 具体例

```text
入力:       [ A1, A2, B1, A3 ]
reg:        /^A/
新しい要素: [ C1, C2 ]

1. mark:
   A1, A2, A3 は一致 -> 空欄
   B1 は不一致 -> そのまま

   [ "", "", B1, "" ]
        ^   ^      ^
      空欄 空欄   空欄

2. fill:
   C1 -> 1つ目の空欄
   C2 -> 2つ目の空欄
   3つ目の空欄: 新しい要素がないので "" のまま

   [ C1, C2, B1, "" ]
```

新しい要素が空欄より多い場合は、余りを末尾に追加します。

```text
入力:       [ A1, B1 ]
reg:        /^A/
新しい要素: [ C1, C2 ]

mark: [ "", B1 ]
fill: [ C1, B1, C2 ]
                  ^^^^ C2 は末尾に追加
```

PAC配列も同じルールです。ただし判定対象は `pac.parent` で、空欄は `nil` になります。

```text
入力PAC:     [ A1(A1-1), A2(A2-1) ]
reg:         /A1/
新しいPAC:   [ A3(A3-1) ]

mark: [ nil,        A2(A2-1) ]
fill: [ A3(A3-1),   A2(A2-1) ]
```

### 文字列配列

```ruby
Yoru::Sequence.process(%w[A1 A2 B1 A3], /^A/, %w[C1 C2])
# => ["C1", "C2", "B1", ""]
```

- `A1`, `A2`, `A3` が空欄になる
- `C1`, `C2` が前の2つの空欄を埋める
- `B1` はそのまま
- 最後の空欄は `new_arr` が足りないため `""` のまま

個別の操作:

```ruby
table = %w[A1 A2 B1 A3]

marked = Yoru::Sequence.mark_as_discarded(table, /^A/)
# => ["", "", "B1", ""]

filled = Yoru::Sequence.fill_blanks(marked, %w[C1 C2])
# => ["C1", "C2", "B1", ""]
```

状態を保持する `Yoru::Machine`:

```ruby
machine = Yoru::Machine.new(%w[A1 B1 A2])
machine.mark_as_discarded(/^A/).fill_blanks(%w[C1])
machine.table
# => ["C1", "B1", ""]
```

### PAC配列

#### ParentAndChild の構造

`Yoru::ParentAndChild` は parent 1つとその children をまとめる小さなコンテナです。

| メンバー | 種別 | 説明 |
|---|---|---|
| `#parent` | reader | parent オブジェクト（通常は文字列） |
| `#children` | accessor | child オブジェクトの配列（初期値は空） |
| `#add_child(*child)` | メソッド | child を追加する。配列は平坦化される |
| `#family` | メソッド | `[parent, *children]` を返す |

```ruby
pac = Yoru::ParentAndChild.new('A1')
pac.add_child('A1-1', 'A1-2')

pac.parent   # => "A1"
pac.children # => ["A1-1", "A1-2"]
pac.family   # => ["A1", "A1-1", "A1-2"]
```

`String#to_pacs` はテキストを行単位で PAC にまとめます。パターンに一致する行が新しい parent になり、それに続く一致しない行が children になります。

```ruby
pacs = "A1\nA1-1\nA2\nA2-1".to_pacs(/^A\d+$/)

pacs.map(&:family)
# => [["A1", "A1-1"], ["A2", "A2-1"]]
```

`Yoru::Sequence.process_pacs` は `pac.parent` だけをパターンと比較します。

```ruby
new_pacs = [Yoru::ParentAndChild.new('A3')]

Yoru::Sequence.process_pacs(pacs, /A1/, new_pacs)
      .map { |pac| pac&.parent }
# => ["A3", "A2"]
```

新しい PAC が足りない場合、埋められない位置は `nil` のままです。

```ruby
Yoru::Sequence.process_pacs(pacs, /A/, []).map { |pac| pac&.parent }
# => [nil, nil]
```

### 注意

- `Yoru::Sequence` は入力を変更せず、新しい配列を返します
- `Yoru::Machine` は自身の `#table` を更新します
- PAC の一致判定は `pac.parent` のみなので、パターンに `-` は不要です
- 空欄の表現が異なります（文字列配列は `''`、PAC配列は `nil`）
