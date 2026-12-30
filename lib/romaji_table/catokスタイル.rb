# -*- coding: utf-8 -*-

module RomajiTable
  # 変換規則を，Windows版ATOKのスタイルファイル（*.STY）にする
  #
  # ローマ字の設定は，次の並びのバイナリ（ビッグエンディアン）を16進数の文字列にしたもの．
  #
  # - 16bit×4:    0，件数，0x0100，0x0002
  # - 16bit×2×96: 文字0x20〜0x7fごとの，開始番号と件数（ローマ字の1文字目）
  # - 4byte×件数: 文字列領域での位置（16bit単位），ローマ字の長さ，かなの長さ
  # - 文字列領域:  ローマ字とかな（半角カナ．濁点と半濁点は独立した文字）
  #
  # 公開されている形式の情報はないので，既存のスタイルファイルから調べた．
  class CATOKスタイル
    # ATOKに登録できるローマ字の数
    C上限 = 550

    # 件数を減らしても残す外来音（これ以外は，小さい文字を付け足して打つ）
    C外来音 = %w[ふぁ ふぃ ふぇ ふぉ ふゅ うぃ うぇ うぉ つぁ つぃ つぇ つぉ
                 くぁ くぃ くぇ くぉ ぐぁ てぃ てゅ でぃ でゅ]

    C特殊文字 = {'ゐ' => 0x10, 'ゑ' => 0x11, 'ゕ' => 0x12, 'ゖ' => 0x13, 'ゎ' => 0x14,
                 '？' => 0x3f}

    # 半角カナ（濁点と半濁点が付くものを含む）への対応表
    C半角 = {}
    (0xff61..0xff9d).each do |符号|
      半角カナ = [符号].pack('U')
      ['', "\uff9e", "\uff9f"].each do |濁点|
        全角 = (半角カナ + 濁点).unicode_normalize(:nfkc)
        C半角[全角] = (半角カナ + 濁点).codepoints if 全角.length == 1
      end
    end

    attr_reader :規則

    # @param [Array] 規則 ローマ字とかなの組の配列
    def initialize(規則)
      # 上限に収まるときは，定義のとおりに登録する
      規則 = 厳選(規則) if 規則.length > C上限
      @規則 = 規則.sort_by(&:first)
      if @規則.length > C上限
        raise "ATOKに登録できるのは#{C上限}個までです（#{@規則.length}個）"
      end
    end

    # スタイルファイルの内容を返す
    #
    # @param [String] 雛形 ATOKから出力したスタイルファイルの内容．
    #   与えると，ローマ字の行だけを差し替え，キーや表示色の設定を残す．
    def スタイルファイル(雛形 = nil)
      行 = "ローマ字=#{バイナリ.unpack1('H*')}".encode('CP932').b
      unless 雛形
        見出し = ["[環境]", "IDCode=ATOKSTYLE36", "Version=28.00", "Revision=1.00",
                  "[カスタマイズ]"].join("\r\n").encode('CP932').b
        return 見出し + "\r\n".b + 行 + "\r\n".b
      end

      対象 = /^#{Regexp.escape('ローマ字='.encode('CP932').b)}\h*/n
      雛形 = 雛形.b
      unless 雛形.start_with?('[環境]'.encode('CP932').b) && 雛形 =~ 対象
        raise 'ATOKのスタイルファイルではありません（［スタイル操作］の［ファイルに出力］で作成してください）'
      end
      雛形.sub(対象) { 行 }
    end

    def バイナリ
      索引 = (0x20..0x7f).flat_map do |符号|
        [@規則.count {|鍵, _| 鍵.ord < 符号}, @規則.count {|鍵, _| 鍵.ord == 符号}]
      end
      位置 = 0
      記録 = ''.b
      文字列 = ''.b
      @規則.each do |鍵, かな|
        値 = 符号化(かな)
        記録 << [位置, 鍵.length, 値.length].pack('nCC')
        文字列 << (鍵.codepoints + 値).pack('n*')
        位置 += 鍵.length + 値.length
      end
      [0, @規則.length, 0x0100, 0x0002, *索引].pack('n*') + 記録 + 文字列
    end

    private

    def 符号化(かな)
      かな.each_char.flat_map do |文字|
        次 = C特殊文字[文字]
        next [次] if 次
        C半角[文字.tr('ぁ-ゔ', 'ァ-ヴ')] or raise "ATOKで使えない文字です: #{文字}"
      end
    end

    # 分けて打っても打鍵数が変わらない規則と，まれな外来音を除く
    def 厳選(規則)
      表 = 規則.to_h {|鍵, かな| [かな, 鍵.length]}
      表.keys.sort_by {|かな| -かな.length}.each do |かな|
        next if かな.length == 1
        表.delete(かな) if まれ?(かな) || 分割打鍵数(かな, 表) <= 表[かな]
      end
      規則.select {|_, かな| 表.key?(かな)}
    end

    def まれ?(かな)
      かな =~ /\A[^いきぎしじちぢにひびぴみりゔ][ぁぃぅぇぉゃゅょ]/ && !C外来音.include?(かな[0, 2])
    end

    # かなを2つ以上の規則に分けて打つときの，最小の打鍵数
    def 分割打鍵数(かな, 表)
      最小 = [0]
      (1..かな.length).each do |終|
        最小[終] = (0...終).map {|始|
          部分 = かな[始...終]
          部分 == かな || !表[部分] ? Float::INFINITY : 最小[始] + 表[部分]
        }.min
      end
      最小.last
    end
  end
end
