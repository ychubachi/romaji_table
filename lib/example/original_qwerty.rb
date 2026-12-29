# -*- coding: utf-8 -*-
## ================================================================
## たんたん配列（仮称，QWERTY用）
## - 鍵の位置はoriginal.rbと同じで，刻印だけがQWERTYになる
## ================================================================

require_relative '../romaji_table'

鍵盤登録 RomajiTable::Qwerty

load File.expand_path('original.rb', __dir__)
