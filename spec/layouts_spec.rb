# -*- coding: utf-8 -*-
require 'open3'
require 'rbconfig'

describe 'romaji_tableコマンド' do
  root = File.expand_path('..', __dir__)

  define_method(:実行) do |名前|
    出力, エラー, 状態 = Open3.capture3(RbConfig.ruby, "#{root}/bin/romaji_table",
                                        "#{root}/layouts/#{名前}.rb")
    expect(エラー).to eq ''
    expect(状態).to be_success
    出力.force_encoding('UTF-8')
  end

  it 'たんたん配列（Dvorak版）の変換表は，tables/mozc/tantan-dvorak.txtと一致する' do
    expect(実行('tantan-dvorak')).to eq File.read("#{root}/tables/mozc/tantan-dvorak.txt", encoding: 'UTF-8')
  end

  it 'たんたん配列（QWERTY版）の変換表は，tables/mozc/tantan-qwerty.txtと一致する' do
    expect(実行('tantan-qwerty')).to eq File.read("#{root}/tables/mozc/tantan-qwerty.txt", encoding: 'UTF-8')
  end

  %w[qwerty dvorak].each do |鍵盤|
    it "shunti IME用のtables/shunti-ime/layout_tantan-#{鍵盤}.tsvは，見出しのほかは変換表と一致する" do
      行 = File.readlines("#{root}/tables/shunti-ime/layout_tantan-#{鍵盤}.tsv", encoding: 'UTF-8')
      expect(行.first(3)).to match [/\A#! name /, "#! kind romaji\n", "#! base empty\n"]
      expect(行.drop(3)).to eq File.readlines("#{root}/tables/mozc/tantan-#{鍵盤}.txt", encoding: 'UTF-8')
    end
  end

  %w[qwerty dvorak].each do |鍵盤|
    it "ATOK用のtables/atok/tantan-#{鍵盤}.STYは，定義から作ったものと一致し，ローマ字の設定だけを含む" do
      出力, エラー, 状態 = Open3.capture3(RbConfig.ruby, "#{root}/bin/romaji_table", '--atok',
                                          "#{root}/layouts/tantan-#{鍵盤}.rb", binmode: true)
      expect(エラー).to eq ''
      expect(状態).to be_success
      内容 = File.binread("#{root}/tables/atok/tantan-#{鍵盤}.STY")
      expect(内容 == 出力).to be true
      設定 = 内容.force_encoding('CP932').encode('UTF-8').split("\r\n").grep(/=/).map {|行| 行[/\A[^=]+/]}
      expect(設定).to eq %w[IDCode Version Revision ローマ字]
    end
  end

  it 'JLOD配列の変換表を出力する' do
    expect(実行('JLOD').lines(chomp: true)).
      to include("dhi\tでぃ", "tnx\tてぃん", "wvq\tうぉん", "vva\tゔぁ", ",\t，")
  end

  it '訓令式の変換表を出力する' do
    expect(実行('訓令式').lines(chomp: true)).to include("ka\tか", "sya\tしゃ")
  end
end
