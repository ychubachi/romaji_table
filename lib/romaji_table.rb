# -*- coding: utf-8 -*-
require_relative "romaji_table/version"
require_relative "romaji_table/c生成器"

# ローマ字入力の変換表を作るDSL
#
# require 'romaji_table'とすると，{RomajiTable::C生成器}のメソッドを，
# レシーバーを書かずに使えるようになる．
module RomajiTable
  # DSLのメソッドを，{C生成器}の実体に渡す
  module Delegator
    def self.delegate(*methods)
      methods.each do |method_name|
        eval <<-RUBY, TOPLEVEL_BINDING, '(__DELEGATE__)', 1
          def #{method_name}(*args, **opts, &b)
            ::RomajiTable::C生成器.
              instance.send(#{method_name.inspect}, *args, **opts, &b)
          end
        RUBY
      end
    end

    delegate(:鍵盤母音順, :鍵盤登録, :二重母音, :二重母音登録, :変換,
             :行拗音化, :変換表, :変換表出力, :文字生成, :五十音合成,
             :直音行, :拗音行, :開拗音行, :合拗音行,
             :シフト,)
  end
end

# SinatraはDSLなんかじゃない、Ruby偽装を使ったマインドコントロールだ！
# - hp12c - http://d.hatena.ne.jp/keyesberry/20110603/p1
