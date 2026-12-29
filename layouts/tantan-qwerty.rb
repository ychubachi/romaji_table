# -*- coding: utf-8 -*-
## ================================================================
## たんたん配列（仮称，QWERTY用）
## - 鍵の位置はtantan.rbと同じで，刻印だけがQWERTYになる
## ================================================================

require_relative '../lib/romaji_table'

鍵盤登録 RomajiTable::Qwerty

load File.expand_path('tantan.rb', __dir__)
