# -*- coding: utf-8 -*-

require 'romaji_table/catokスタイル'

describe RomajiTable::CATOKスタイル do
  def スタイル(*規則)
    RomajiTable::CATOKスタイル.new(規則)
  end

  it 'ローマ字の昇順で，ATOKの形式のバイナリにする' do
    d = スタイル(['ka', 'が'], ['a', 'あ']).バイナリ
    expect(d[0, 8].unpack('n*')).to eq [0, 2, 0x0100, 0x0002]
    expect(d[8 + 4 * ('k'.ord - 0x20), 4].unpack('n*')).to eq [1, 1]
    expect(d[0x188, 8].unpack('nCCnCC')).to eq [0, 1, 1, 2, 2, 2]
    expect(d[0x190..-1].unpack('n*')).to eq [0x61, 0xff71, 0x6b, 0x61, 0xff76, 0xff9e]
  end

  it '上限に収まるときは，規則を間引かない' do
    r = スタイル(['fh', 'か'], ['j', 'い'], ['fgj', 'かい']).規則
    expect(r.map(&:last)).to contain_exactly('か', 'い', 'かい')
  end

  it '上限を超えるときは，分けて打っても打鍵数が変わらない規則を除く' do
    # 「かい」などは除けるが，「きょう」と2打の規則は除けない
    文字 = 'さしすせそたちつてとなにぬねのはひふへほまみむめも'.chars
    ほか = 文字.product(文字).first(546).map {|組| ['ab', 組.join]}
    r = スタイル(['fh', 'か'], ['j', 'い'], ['k', 'う'], ['fgj', 'かい'], ['fgk', 'かう'], ['ffj', 'きょう'], *ほか).規則
    expect(r.length).to eq 550
    expect(r.map(&:last)).to include('か', 'い', 'う', 'きょう')
    expect(r.map(&:last)).not_to include('かい', 'かう')
  end

  it '上限を超えると例外発生' do
    文字 = 'あいうえおかきくけこさしすせそたちつてとなにぬねの'.chars
    規則 = 文字.product(文字).first(551).map {|組| ['a', 組.join]}
    expect{スタイル(*規則.first(550))}.not_to raise_error
    expect{スタイル(*規則)}.to raise_error 'ATOKに登録できるのは550個までです（551個）'
  end

  it 'ATOKで使えない文字があれば例外発生' do
    expect{スタイル(['a', '漢']).バイナリ}.to raise_error 'ATOKで使えない文字です: 漢'
  end

  it '雛形を与えると，ローマ字の行だけを差し替える' do
    雛形 = "[環境]\r\nIDCode=ATOKSTYLE36\r\n[カスタマイズ]\r\nキー=00FF\r\nローマ字=0000\r\n表示色=30\r\n".encode('CP932')
    s = スタイル(['a', 'あ'])
    行 = s.スタイルファイル(雛形).force_encoding('CP932').encode('UTF-8').split("\r\n")
    expect(行).to eq ['[環境]', 'IDCode=ATOKSTYLE36', '[カスタマイズ]', 'キー=00FF',
                      "ローマ字=#{s.バイナリ.unpack1('H*')}", '表示色=30']
  end

  it 'スタイルファイルでない雛形を与えると例外発生' do
    expect{スタイル(['a', 'あ']).スタイルファイル('ローマ字設定=')}.to raise_error(/スタイルファイルではありません/)
  end
end
