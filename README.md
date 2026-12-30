# RomajiTable

ローマ字入力の変換表を作るための，RubyによるDSLです．Google日本語入力やMozc，Windows版ATOKで使える独自の配列を定義できます．

## たんたん配列（仮称）

たんたん、たたんと打てる♪50音表が分かれば誰でも打てる♫

左手で子音，右手で母音を打つ配列です．打ち方は，次のマニュアルを参照してください．

![たんたん配列（仮称）の配列図（QWERTY版）](docs/images/layout-qwerty.svg)

- [QWERTY版](docs/MANUAL-qwerty.org)（変換表は`tables/mozc/tantan-qwerty.txt`）
- [Dvorak版](docs/MANUAL-dvorak.org)（変換表は`tables/mozc/tantan-dvorak.txt`）

変換表をIMEに読み込む方法も，マニュアルにあります．

## 準備

Ruby 4.1で動作を確認しています．

    $ git clone https://github.com/ychubachi/romaji_table.git
    $ cd romaji_table
    $ bundle install

## 使い方

定義ファイルから変換表を作ります．

    $ bin/romaji_table layouts/tantan-qwerty.rb > tables/mozc/tantan-qwerty.txt

Windows版ATOKのスタイルファイルも作成できます．自分のATOKから出力したスタイルファイル（`ATOK36.STY`）をもとに，ローマ字の設定だけを差し替えます．手順はマニュアルにあります．

    $ bin/romaji_table --atok=ATOK36.STY layouts/tantan-qwerty.rb > tantan.STY

`layouts/`には，次の定義があります．

- `tantan.rb`: たんたん配列（QWERTY版とDvorak版に共通の定義）
- `tantan-qwerty.rb`: たんたん配列（QWERTY版）
- `tantan-dvorak.rb`: たんたん配列（Dvorak版）
- `JLOD.rb`: JLOD配列
- `訓令式.rb`: 訓令式ローマ字

## 開発

配列の定義（`layouts/tantan.rb`）を変えたら，変換表と配列図を作り直してテストします．

    $ bundle exec rake tables
    $ bundle exec rake

`tables/mozc/`はMozc・Google日本語入力用，`tables/shunti-ime/`はshunti IME（Windows版）用です．
`tmp/ATOK36.STY`（ATOKから出力したスタイルファイル）があれば，ATOK用のファイルも`tmp/`に作ります．
テストでは，マニュアルにある打ち方の例が変換表と一致するかも確かめます．

DSLのメソッドの説明（APIの文書）は，次のコマンドで`doc/`に作れます．

    $ bundle exec rake yard

## ライセンス

MITライセンスです（[LICENSE.txt](LICENSE.txt)）．
