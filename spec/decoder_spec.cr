require "spec"
require "../src/kino-alac"

describe Kino::ALAC::Decoder do
  it "rejects malformed configuration without the Kino umbrella" do
    expect_raises(Kino::ALAC::Error) { Kino::ALAC::Decoder.new(Bytes.empty) }
  end
end

describe "standalone ALAC packet decoding" do
  ["1-16", "1-24", "2-16", "2-24", "noise", "silence"].each do |name|
    it "decodes #{name} without a container or other Kino shards" do
      base = "#{__DIR__}/fixtures/#{name}"
      decoder = Kino::ALAC::Decoder.new(File.read("#{base}.config").to_slice)
      actual = decoder.decode(File.read("#{base}.packet").to_slice)
      expected = File.read("#{base}.f32").to_slice
      (actual.size * 4).should eq(expected.size)
      actual.size.times do |index|
        actual[index].should eq(IO::ByteFormat::LittleEndian.decode(Float32, expected[index * 4, 4]))
      end
    end
  end
end
