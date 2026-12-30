# -*- coding: utf-8 -*-

# マニュアルにある打ち方の例（「かな ~fh ah~」の形）を，変換表と照合する
describe '打ち方マニュアル' do
  root = File.expand_path('..', __dir__)

  # 打鍵を，変換表の最も長い規則から順に当てはめて，かなにする
  def かなにする(打鍵, 表)
    残り = 打鍵.delete(' ')
    結果 = +''
    until 残り.empty?
      鍵 = 残り.length.clamp(1, 4).downto(1).map {|長さ| 残り[0, 長さ]}.find {|x| 表.key?(x)}
      return nil unless 鍵
      結果 << 表[鍵]
      残り = 残り[鍵.length..-1]
    end
    結果
  end

  {'docs/MANUAL-qwerty.org' => 'tables/mozc/tantan-qwerty.txt',
   'docs/MANUAL-dvorak.org' => 'tables/mozc/tantan-dvorak.txt'}.each do |マニュアル, 変換表|
    it "#{マニュアル}の例は，#{変換表}と一致する" do
      表 = File.readlines("#{root}/#{変換表}", chomp: true, encoding: 'UTF-8').to_h {|行| 行.split("\t")}
      位置 = 表.to_h {|鍵, かな| [かな, 鍵]}
      件数 = 0
      誤り = []

      File.foreach("#{root}/#{マニュアル}", encoding: 'UTF-8').with_index(1) do |行, 行番号|
        行.scan(/(?<=^|[\s|。、）])([ぁ-ゖー、。？・「」]+) +~([^~]+)~/) do |かな, 打鍵|
          # 文中の助詞と，キー以外の語（ファイル名など）は例ではない
          next if %w[と または].include?(かな) || 打鍵 =~ /[A-Z]|\.txt|\.rb/
          かな = かな[/「([^「」]+)」\z/, 1] || かな.sub(/\A.*[、。](?=.)/, '')  # 前の文を除く
          件数 += 1
          # 「か ~f~」のように，子音のキーだけを示す説明もある
          子音 = 打鍵.length == 1 && 位置[かな].to_s.length == 2 && 位置[かな].start_with?(打鍵)
          next if 子音 || かなにする(打鍵, 表) == かな
          誤り << "#{行番号}行目: #{かな} ~#{打鍵}~ → #{かなにする(打鍵, 表) || '該当なし'}"
        end
      end

      expect(誤り).to eq []
      expect(件数).to be > 200  # 書式が変わって，照合されなくなるのを防ぐ
    end
  end
end
