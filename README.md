# RomajiTable

TODO: Write a gem description

New product name:
  Rational Japanese Input
  Rational Japanese Layout
  Rational Japanese Syllabary Input Method, or Syllabary Method

## Installation

Add this line to your application's Gemfile:

    gem 'romaji_table'

And then execute:

    $ bundle

Or install it yourself as:

    $ gem install romaji_table

## Usage

    $ bin/romaji_table lib/example/original_qwerty.rb > original_qwerty.txt

`lib/example/original.rb`は，左手で子音，右手で母音を打つ「たんたん配列（仮称）」の定義です．打ち方は，次のマニュアルを参照してください．

![たんたん配列（仮称）の配列図（QWERTY版）](images/layout-qwerty.svg)

- [QWERTY版](MANUAL-qwerty.org)（変換表は`original_qwerty.txt`）
- [Dvorak版](MANUAL-dvorak.org)（変換表は`original.txt`）

Windows版ATOKのスタイルファイルも作成できます．

    $ bin/romaji_table --atok=ATOK36.STY lib/example/original_qwerty.rb > tantan.STY

配列の定義（`lib/example/original.rb`）を変えたら，変換表と配列図を作り直してテストします．

    $ bundle exec rake tables
    $ bundle exec rspec

`tmp/ATOK36.STY`（ATOKから出力したスタイルファイル）があれば，ATOK用のファイルも`tmp/`に作ります．
テストでは，マニュアルにある打ち方の例が変換表と一致するかも確かめます．

## Contributing

1. Fork it
2. Create your feature branch (`git checkout -b my-new-feature`)
3. Commit your changes (`git commit -am 'Add some feature'`)
4. Push to the branch (`git push origin my-new-feature`)
5. Create new Pull Request
