# RomajiTable

ローマ字入力の変換表を作るための，RubyによるDSLです．Google日本語入力やMozc，Windows版ATOKで使える独自の配列を定義できます．

## たんたん配列（仮称）

たんたん、たたんと打てる♪50音表が分かれば誰でも打てる♫

左手で子音，右手で母音を打つ配列です．打ち方は，次のマニュアルを参照してください．

![たんたん配列（仮称）の配列図（QWERTY版）](images/layout-qwerty.svg)

- [QWERTY版](MANUAL-qwerty.org)（変換表は`original_qwerty.txt`）
- [Dvorak版](MANUAL-dvorak.org)（変換表は`original.txt`）

変換表をIMEに読み込む方法も，マニュアルにあります．

## 準備

Ruby 4.1で動作を確認しています．

    $ git clone https://github.com/ychubachi/romaji_table.git
    $ cd romaji_table
    $ bundle install

## 使い方

定義ファイルから変換表を作ります．

    $ bin/romaji_table lib/example/original_qwerty.rb > original_qwerty.txt

Windows版ATOKのスタイルファイルも作成できます．

    $ bin/romaji_table --atok=ATOK36.STY lib/example/original_qwerty.rb > tantan.STY

`lib/example/`には，次の定義があります．

- `original.rb`: たんたん配列（Dvorak版）
- `original_qwerty.rb`: たんたん配列（QWERTY版）
- `JLOD.rb`: JLOD配列
- `訓令式.rb`: 訓令式ローマ字

## 開発

配列の定義（`lib/example/original.rb`）を変えたら，変換表と配列図を作り直してテストします．

    $ bundle exec rake tables
    $ bundle exec rspec

`tmp/ATOK36.STY`（ATOKから出力したスタイルファイル）があれば，ATOK用のファイルも`tmp/`に作ります．
テストでは，マニュアルにある打ち方の例が変換表と一致するかも確かめます．

## ライセンス

MITライセンスです（[LICENSE.txt](LICENSE.txt)）．
