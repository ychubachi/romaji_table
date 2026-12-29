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

# 変換表，配列図，ATOKのスタイルファイルを作り直す
#
# ATOK用は，元になるスタイルファイルがあるときだけ作る．
# 場所は，環境変数ATOKで変えられる（例: rake tables ATOK=~/ATOK36.STY）
desc '変換表と配列図（とATOKのスタイルファイル）を生成する'
task :tables do
  雛形 = File.expand_path(ENV['ATOK'] || 'tmp/ATOK36.STY')
  abort "ファイルが見つかりません: #{雛形}" if ENV['ATOK'] && !File.file?(雛形)

  生成 = lambda do |出力先, *引数|
    内容 = IO.popen([RbConfig.ruby, *引数], 'rb', &:read)
    abort "#{出力先}を生成できませんでした" unless $?.success?
    変更 = !File.exist?(出力先) || File.binread(出力先) != 内容
    File.binwrite(出力先, 内容) if 変更
    puts "#{出力先}: #{変更 ? '更新' : '変更なし'}"
  end

  {'tantan' => 'dvorak', 'tantan-qwerty' => 'qwerty'}.each do |定義, 鍵盤|
    生成.call("tables/tantan-#{鍵盤}.txt", 'bin/romaji_table', "layouts/#{定義}.rb")
    生成.call("docs/images/layout-#{鍵盤}.svg", 'script/layout_svg', 鍵盤, "tables/tantan-#{鍵盤}.txt")
    next unless File.file?(雛形)
    mkdir_p 'tmp', verbose: false
    生成.call("tmp/tantan_#{鍵盤}.STY", 'bin/romaji_table', "--atok=#{雛形}", "layouts/#{定義}.rb")
  end
  puts "ATOK用は作りませんでした（#{雛形}がありません）" unless File.file?(雛形)
end

task :default => [:spec, :cucumber]
