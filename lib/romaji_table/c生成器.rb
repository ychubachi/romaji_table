#!/usr/bin/env ruby
# -*- coding: utf-8 -*-

require_relative 'c鍵盤'
require_relative 'c五十音'
require_relative 'c変換表'

require 'singleton'

module RomajiTable
  # QWERTY配列の刻印（{C生成器#鍵盤登録}に渡す）
  Qwerty = C鍵盤::Qwerty

  # Dvorak配列の刻印（{C生成器#鍵盤登録}に渡す）
  Dvorak = C鍵盤::Dvorak

  # ローマ字変換表生成器
  class C生成器
    include Singleton

    # 鍵盤にある母音の順番を左からの番号で指定
    attr :鍵盤母音順

    # {RomajiTable::C五十音}の実体への参照
    attr :五十音

    # {RomajiTable::C鍵盤}の実体への参照
    attr :鍵盤

    # nilへのエイリアス
    C省略 = nil

    def initialize
      @五十音 = C五十音.new
      @鍵盤   = C鍵盤.new
      @変換表 = C変換表.new(@鍵盤)

      @二重母音 = nil

      # 01234    04321
      # aiueo -> aoeui
      @鍵盤母音順 = [0, 4, 3, 2, 1]
    end

    # 打鍵をローマ字にするときの，鍵盤の刻印を選ぶ．省略時はDvorakである．
    #
    # @param [Hash] 鍵盤 {Qwerty}または{Dvorak}
    def 鍵盤登録(鍵盤)
      @鍵盤.登録 鍵盤
    end

    # 「番号」を省略した確定鍵に，あいうえおの順で割り当てる鍵を決める．
    #
    # @param [Array<Integer>] 母音順 「あいうえお」それぞれの鍵の番号（左から0〜4）
    def 鍵盤母音順(母音順)
      @鍵盤母音順 = 母音順
    end

    # 「か」「が」「ぱ」などの行．
    #
    # @return [Array<Symbol>] 行の名前（:か行など）の配列
    def 直音行
      @五十音.直音行.dup
    end

    # 拗音を作れる行（あ行，や行，わ行を除き，ゔ行を加えた直音の行）．
    #
    # @return [Array<Symbol>] 行の名前（:か行など）の配列
    def 拗音行
      @五十音.拗音行.dup
    end

    # 「きゃ」「しゃ」などの行．
    #
    # @return [Array<Symbol>] 行の名前（:きゃ行など）の配列
    def 開拗音行
      @五十音.開拗音行.dup
    end

    # 「くぁ」「ふぁ」などの行．
    #
    # @return [Array<Symbol>] 行の名前（:くぁ行など）の配列
    def 合拗音行
      @五十音.合拗音行.dup
    end

    # 行と列から，拗音の行の名前を作る．
    #
    # @example
    #   行拗音化(:か行, :い列, :ゃ行) # => :きゃ行
    def 行拗音化(行, 列, 拗音)
      @五十音.拗音(行, 列, 拗音)
    end

    # 子音と母音の位置を指定する．
    #
    # @example
    #   変換 :か行, 開始鍵: {左右: :左, 段: :中, 番号: 3}, 確定鍵: {左右: :右, 段: :中}
    #
    # @param [String, Array<String>, Symbol] 文字 打鍵順序に対応づけるひらがなである．
    #   「文字」がStringのときは1文字毎に，Arrayの場合は要素毎に変換規則を生成する．
    #   またSymbolの場合，{C五十音#表}の行を表す．
    # @param [Hash] 開始鍵 子音の位置を指定するHash．位置の内容を省略することはできない．
    # @param [Array, Hash] 確定鍵 母音の位置を指定するArrayもしくはHash．
    #   Hashの場合，内部で{#確定鍵正規化}する．
    #   また，省略した（nil）場合，鍵盤にある母音の位置になる．
    #   いずれの場合も，必ず「文字」と同じ長さになるようにすること．
    # @return [Array] ローマ字変換列
    # @todo 中間鍵を配列でも渡せるようにする
    def 変換(文字, 追加文字: '', 開始鍵: nil, 中間鍵: nil, 確定鍵: nil, 次開始鍵: nil)
      # # Uncomment a floowing line when you need.
      # IceNine.deep_freeze([文字, 追加文字, 開始鍵, 中間鍵, 確定鍵])
      文字配列   = 文字正規化(文字)
      中間鍵配列 = 中間鍵正規化(中間鍵)
      確定鍵配列 = 確定鍵正規化(確定鍵)

      if 開始鍵 && 開始鍵.is_a?(Hash) == false
        raise '開始鍵は連想配列で指定，または，省略してください'
      end

      if 文字配列.length != 確定鍵配列.length
        raise '文字は確定鍵と同じ文字数で指定してください'
      end

      中間鍵配列 = 段省略(中間鍵配列, 開始鍵)
      確定鍵配列 = 段省略(確定鍵配列, 開始鍵)

      打鍵順 = []
      開始鍵     and 打鍵順 += [開始鍵]
      中間鍵配列 and 打鍵順 += 中間鍵配列

      結果 = []
      [文字配列, 確定鍵配列].transpose.each do | (文字i, 確定鍵i) |
        結果 << @変換表.追加(文字i + 追加文字, 打鍵順 + [確定鍵i], 次開始鍵: 次開始鍵)
      end
      結果
    end

    # 複数の行に，まとめて{#二重母音}を当てはめる．
    #
    # @param [Array<Symbol>] 行配列 行の名前の配列
    # @param [Array<String>] 母音 ['あい', 'うう']など
    # @param [Array] 拗音化 {#行拗音化}に渡す列と拗音行（省略可）
    # @yield [文字, 行] かなの配列と，元の行の名前
    # @return [Array] かなの配列と行の名前の組の配列
    def 文字生成(行配列, 母音, 拗音化: nil, &block)
      if 行配列.is_a?(Array) == false
        raise '行は配列で指定してください'
      end
      元母音, @二重母音 = @二重母音, 母音
      結果 = []
      行配列.each do |行|
        行x =
          if 拗音化
            行拗音化(行, 拗音化[0], 拗音化[1])
          else
            行
          end
        文字 = 二重母音(行x)
        yield 文字, 行 if block
        結果 << [文字, 行]
      end
      @二重母音 = 元母音
      結果
    end

    # {#二重母音}で使う，2文字の母音の組を登録する．
    #
    # @param [Array<String>] 二重母音 ['あい', 'うう']など
    def 二重母音登録(二重母音)
      @二重母音 = 二重母音
    end

    # 登録した母音の組を，行に当てはめる．
    #
    # @example
    #   二重母音登録 ['あい', 'おう']
    #   二重母音(:か行) # => ['かい', 'こう']
    #
    # @param [Symbol, Array<String>] 行 行の名前，または，5文字のかなの配列
    # @return [Array<String>]
    def 二重母音(行)
      if @二重母音 == nil
        raise '二重母音が登録されてません'
      end

      case 行
      when Symbol
        行 = @五十音.表[行]
      end

      結果 = []
      @二重母音.each do |二重母音|
        列 = @五十音.表[:あ行].index(二重母音[0])
        if 列 == C省略
          raise "「#{二重母音[0]}」はあ行の文字ではありません"
        end
        結果 << "#{行[列]}#{二重母音[1]}"
      end
      結果
    end

    # 登録した変換規則を，標準出力に書き出す．配列の定義の最後に呼ぶ．
    def 変換表出力
      @変換表.出力
    end

    # 登録した変換規則を，すべて消す．
    def 変換表消去
      @変換表.消去
    end

    # 複数の行のかなを，まとめて作る．
    #
    # @example 行のかなを，そのまま取り出す
    #   五十音合成([:か行]) # => [[['か', 'き', 'く', 'け', 'こ'], :か行]]
    # @example 「あ列」のかなに，「あ行」のかなを続ける
    #   五十音合成([:か行], 列: :あ列, 行: :あ行)
    #   # => [[['かあ', 'かい', 'かう', 'かえ', 'かお'], :か行]]
    #
    # @param [Array<Symbol>] 対象行 行の名前の配列
    # @param [Symbol] 列 取り出す列（:あ列など．省略すると，行のかなすべて）
    # @param [Symbol, Array<String>] 行 列のかなに続ける行（:あ行，:ぁ行など）
    # @return [Array] かなの配列と，子音の行の名前の組の配列．
    #   拗音の行は，元の行の名前（:きゃ行なら:か行）になる．
    def 五十音合成(対象行, 列: nil, 行: nil)
      @五十音.合成(対象行, 列: 列, 行: 行)
    end

    # 鍵の位置を，Shiftキーと一緒に打つ位置にする．
    #
    # @param [Hash] 位置
    # @return [Hash]
    def シフト(位置)
      C鍵盤.シフト(位置)
    end

    private

    # 指定に基づき，「かな」の配列を得る操作
    #
    # @param [Array, String, Symbol] 文字
    #        かな（'かきくけこ'，['きゃ', 'きゅ', 'きょ'], :さ行）など．
    #        配列の場合は，そのまま返す．
    #        文字列の場合は，1文字ごとの配列にする．
    # @return [Array] かなの配列
    def 文字正規化(文字)
      case 文字
      when Array
        文字
      when String
        文字.split("")
      when Symbol
        @五十音.表[文字]
      else
        raise '文字はシンボル，文字列，配列で指定してください'
      end
    end

    def 中間鍵正規化(中間鍵)
      case 中間鍵
      when Array
        Marshal.load(Marshal.dump(中間鍵))
      when Hash
        [中間鍵.dup]
      when nil
        []
      else
        raise '中間鍵は連想配列または配列で指定，または，省略してください'
      end
    end


    def 確定鍵正規化(確定鍵)
      case 確定鍵
      when Array
        Marshal.load(Marshal.dump(確定鍵))
      when Hash
        case
        when 確定鍵[:番号] || 確定鍵[:範囲外]
          [確定鍵.dup]  # 段省略で，渡された連想配列を書き換えないようにする
        else
          if @鍵盤母音順
          else
            raise '確定鍵の番号を省略する場合は鍵盤母音順を設定してください'
          end
          結果 = []
          for 番号 in 0..4
            x = 確定鍵.dup
            x[:番号] = @鍵盤母音順[番号]
            結果 << x
          end
          結果
        end
      when nil
        @鍵盤.母音
      else
        raise '確定鍵は連想配列または配列で指定，または，省略してください'
      end
    end

    def 段省略(鍵配列, 参照鍵)
      鍵配列.each do |鍵i|
        if 鍵i[:範囲外] == nil && 鍵i[:段] == C省略
          鍵i[:段] = 参照鍵[:段]
        end
      end
    end
  end
end
