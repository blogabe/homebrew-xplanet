class Xplanet2 < Formula
  desc "Xplanet 2 renderer with JPL CSPICE and macOS presenter"
  homepage "https://github.com/blogabe/xplanet-renderer"
  url "https://github.com/blogabe/xplanet-renderer/releases/download/v2.2.0/xplanet-2.2.0-source.tar.gz"
  sha256 "1b5dfb1b27d1e26db6db02656ee3ae0b5e2b56591b901d199cea95a38b80e5e8"
  version "2.2.0"
  license all_of: ["GPL-2.0-or-later", "MIT"]

  depends_on macos: :sequoia
  depends_on arch: :arm64
  depends_on "cspice" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "jpeg-turbo"

  conflicts_with "xplanet2-cspice", because: "both install the xplanet2 command"

  def install
    cspice_lib = Formula["cspice"].opt_lib
    odie "Homebrew CSPICE static library not found" unless (cspice_lib/"libcspice.a").file?

    ENV["CSPICE_LIB_DIR"] = cspice_lib.to_s
    # The 1.6.2 formula owns its public helper and share/xplanet tree.
    # Keep the helper, renderer data and notices in this formula's keg.
    system "sh", "build-package.sh", libexec, "--with-cspice"
    bin.install_symlink libexec/"bin/xplanet2"
    man1.install_symlink libexec/"share/man/man1/xplanet2.1"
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
    assert_match /^\.TH XPLANET2 1 /, (man1/"xplanet2.1").read
    version_output = shell_output("#{renderer} -version")
    assert_match "#{version} (Rust renderer; TOML runtime)", version_output
    assert_match(/^\s+CSPICE_N\d+$/, version_output)
    assert_match "Usage: xplanet-desktop", shell_output("#{presenter} --help")

    system renderer, "--scene", sample, "--output", testpath/"frame.png"
    assert_equal "\x89PNG\r\n\x1a\n".b, (testpath/"frame.png").binread(8)

    # An authored scene outside the keg has neither of these stock files.
    (testpath/"authored.toml").write <<~TOML
      schema_version = 1
      palette = "rgb.txt"
      [clock]
      utc = "2026-12-06T10:00:00Z"
      seed = 47
      [maps]
      solid_rgb = [10, 35, 91]
      [output]
      width = 192
      height = 96
      [label]
      font = "fonts/FreeMonoBold.ttf"
      offset = "+10+10"
      color_rgb = [255, 255, 255]
    TOML
    refute_path_exists testpath/"rgb.txt"
    refute_path_exists testpath/"fonts"
    system renderer, "--scene", testpath/"authored.toml", "--output", testpath/"authored.png"
    assert_equal "\x89PNG\r\n\x1a\n".b, (testpath/"authored.png").binread(8)
  end
end
