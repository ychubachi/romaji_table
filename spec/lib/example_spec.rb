# -*- coding: utf-8 -*-
require 'open3'
require 'rbconfig'

describe 'romaji_tableコマンド' do
  root = File.expand_path('../..', __dir__)

  define_method(:実行) do |名前|
    出力, エラー, 状態 = Open3.capture3(RbConfig.ruby, "#{root}/bin/romaji_table",
                                        "#{root}/lib/example/#{名前}.rb")
    expect(エラー).to eq ''
    expect(状態).to be_success
    出力.force_encoding('UTF-8')
  end

  it 'オリジナル配列の変換表は，original.txtと一致する' do
    expect(実行('original')).to eq File.read("#{root}/original.txt", encoding: 'UTF-8')
  end

  it 'オリジナル配列（QWERTY用）の変換表は，original_qwerty.txtと一致する' do
    expect(実行('original_qwerty')).to eq File.read("#{root}/original_qwerty.txt", encoding: 'UTF-8')
  end

  it 'JLOD配列の変換表を出力する' do
    expect(実行('JLOD').lines(chomp: true)).
      to include("dhi\tでぃ", "tnx\tてぃん", "wvq\tうぉん", "vva\tゔぁ", ",\t，")
  end

  it '訓令式の変換表を出力する' do
    expect(実行('訓令式').lines(chomp: true)).to include("ka\tか", "sya\tしゃ")
  end
end
