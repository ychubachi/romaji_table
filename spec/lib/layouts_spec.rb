# -*- coding: utf-8 -*-
require 'open3'
require 'rbconfig'

describe 'romaji_tableコマンド' do
  root = File.expand_path('../..', __dir__)

  define_method(:実行) do |名前|
    出力, エラー, 状態 = Open3.capture3(RbConfig.ruby, "#{root}/bin/romaji_table",
                                        "#{root}/layouts/#{名前}.rb")
    expect(エラー).to eq ''
    expect(状態).to be_success
    出力.force_encoding('UTF-8')
  end

  it 'たんたん配列（Dvorak版）の変換表は，tables/tantan-dvorak.txtと一致する' do
    expect(実行('tantan')).to eq File.read("#{root}/tables/tantan-dvorak.txt", encoding: 'UTF-8')
  end

  it 'たんたん配列（QWERTY版）の変換表は，tables/tantan-qwerty.txtと一致する' do
    expect(実行('tantan-qwerty')).to eq File.read("#{root}/tables/tantan-qwerty.txt", encoding: 'UTF-8')
  end

  %w[qwerty dvorak].each do |鍵盤|
    it "shunti IME用のtables/layout_tantan-#{鍵盤}.tsvは，見出しのほかは変換表と一致する" do
      行 = File.readlines("#{root}/tables/layout_tantan-#{鍵盤}.tsv", encoding: 'UTF-8')
      expect(行.first(3)).to match [/\A#! name /, "#! kind romaji\n", "#! base empty\n"]
      expect(行.drop(3)).to eq File.readlines("#{root}/tables/tantan-#{鍵盤}.txt", encoding: 'UTF-8')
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
