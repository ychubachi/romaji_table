require "bundler/gem_tasks"

require 'rspec/core/rake_task'
RSpec::Core::RakeTask.new(:spec)

require 'yard'
YARD::Rake::YardocTask.new do |t|
  t.files   = ['lib/**/*.rb', 'layouts/*.rb', 'spec/**/*_spec.rb']
  t.options = ['--private'] # optional arguments
end

require 'cucumber/rake/task'
Cucumber::Rake::Task.new do |t|
  t.cucumber_opts = %w{--format pretty}
end

# 変換表，配列図，shunti IMEの配列ファイル，ATOKのスタイルファイルを作り直す
#
# tables/atokのファイルは，ローマ字の設定だけを含む．
# 自分のATOKから出力したスタイルファイル（tmp/ATOK36.STY）があれば，キーや表示色の
# 設定を残したファイルもtmpに作る（個人の設定を含むので，公開しない）．
# 場所は，環境変数ATOKで変えられる（例: rake tables ATOK=~/ATOK36.STY）
desc '各IME用の変換表と配列図を生成する'
task :tables do
  雛形 = File.expand_path(ENV['ATOK'] || 'tmp/ATOK36.STY')
  abort "ファイルが見つかりません: #{雛形}" if ENV['ATOK'] && !File.file?(雛形)

  書込 = lambda do |出力先, 内容|
    変更 = !File.exist?(出力先) || File.binread(出力先) != 内容
    File.binwrite(出力先, 内容) if 変更
    puts "#{出力先}: #{変更 ? '更新' : '変更なし'}"
  end
  生成 = lambda do |出力先, *引数|
    内容 = IO.popen([RbConfig.ruby, *引数], 'rb', &:read)
    abort "#{出力先}を生成できませんでした" unless $?.success?
    書込.call(出力先, 内容)
  end

  %w[dvorak qwerty].each do |鍵盤|
    定義 = "layouts/tantan-#{鍵盤}.rb"
    生成.call("tables/mozc/tantan-#{鍵盤}.txt", 'bin/romaji_table', 定義)
    # shunti IMEの配列ファイルは，変換表の先頭に見出しを付けたもの
    # （base emptyは，標準のローマ字を使わない指定）
    見出し = "#! name たんたん配列（仮称，#{鍵盤 == 'qwerty' ? 'QWERTY' : 'Dvorak'}版）\n#! kind romaji\n#! base empty\n"
    書込.call("tables/shunti-ime/layout_tantan-#{鍵盤}.tsv", 見出し.b + File.binread("tables/mozc/tantan-#{鍵盤}.txt"))
    生成.call("docs/images/layout-#{鍵盤}.svg", 'script/layout_svg', 鍵盤, "tables/mozc/tantan-#{鍵盤}.txt")
    生成.call("tables/atok/tantan-#{鍵盤}.STY", 'bin/romaji_table', '--atok', 定義)
    next unless File.file?(雛形)
    mkdir_p 'tmp', verbose: false
    生成.call("tmp/tantan_#{鍵盤}.STY", 'bin/romaji_table', "--atok=#{雛形}", 定義)
  end
end

task :default => [:spec, :cucumber]
