# -*- coding: utf-8 -*-
require 'open3'
require 'rbconfig'

describe '配列図' do
  root = File.expand_path('..', __dir__)

  {'qwerty' => 'tables/mozc/tantan-qwerty.txt', 'dvorak' => 'tables/mozc/tantan-dvorak.txt'}.each do |鍵盤, 変換表|
    it "docs/images/layout-#{鍵盤}.svgは，#{変換表}から作ったものと一致する（違えばrake tablesで作り直す）" do
      出力, エラー, 状態 = Open3.capture3(RbConfig.ruby, "#{root}/script/layout_svg", 鍵盤, "#{root}/#{変換表}")
      expect(エラー).to eq ''
      expect(状態).to be_success
      expect(出力.b == File.binread("#{root}/docs/images/layout-#{鍵盤}.svg")).to be true
    end
  end
end
