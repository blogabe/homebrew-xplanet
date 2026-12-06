class Xplanet2 < Formula
  desc "Xplanet 2 renderer and macOS presenter"
  homepage "https://github.com/blogabe/xplanet-renderer"
  url "https://github.com/blogabe/xplanet-renderer/releases/download/v2.0.0/xplanet-2.0.0-source.tar.gz"
  sha256 "fae56b2cf11935567f230828c6d975d229d4411025ce243b7a772ed061e90d6f"
  version "2.0.0"
  license all_of: ["GPL-2.0-or-later", "MIT"]

  depends_on macos: :sequoia
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "freetype"
  depends_on "jpeg-turbo"

  def install
    # The 1.6.2 formula owns its public helper and share/xplanet tree.
    # Keep this candidate's helper, data, and notices in its private keg.
    system "sh", "build-package.sh", libexec
    bin.install_symlink libexec/"bin/xplanet2"
  end

  test do
    renderer = bin/"xplanet2"
    private_renderer = libexec/"bin/xplanet2"
    presenter = libexec/"bin/xplanet-desktop"
    sample = libexec/"share/xplanet/earth.scene.toml"

    assert_equal ["xplanet2"], bin.children.map { |entry| entry.basename.to_s }.sort
    assert_predicate renderer, :symlink?
    assert_equal private_renderer.realpath, renderer.realpath
    assert_predicate presenter, :executable?
    assert_match "#{version} (Rust renderer; TOML runtime)",
                 shell_output("#{renderer} -version")
    assert_match "Usage: xplanet-desktop", shell_output("#{presenter} --help")
    system renderer, "--scene", sample, "--output", testpath/"frame.png"
    assert_equal "\x89PNG\r\n\x1a\n".b, (testpath/"frame.png").binread(8)
  end
end
