class Blueboxctl < Formula
  desc "Run one Python script on short-lived Google Cloud compute"
  homepage "https://github.com/pabloturati/blueboxctl"
  url "https://github.com/pabloturati/blueboxctl/releases/download/v0.3.0rc1/blueboxctl-0.3.0rc1-py3-none-any.whl",
      using: :nounzip
  version "0.3.0rc1"
  sha256 "1974996017b05305a3590401b3423076aac45e979aa02a4ec455debd6b4ae57a"
  license "Apache-2.0"

  depends_on "python@3.14"

  resource "requirements" do
    url "https://github.com/pabloturati/blueboxctl/releases/download/v0.3.0rc1/requirements.txt",
        using: :nounzip
    sha256 "f63c23da8ffc9a34075e183eda5706562f1ee73e5021fc70dcfaadb5ad198ead"
  end

  def install
    python3 = formula_opt_bin("python@3.14")/"python3.14"
    system python3, "-m", "venv", libexec

    resource("requirements").stage do
      system libexec/"bin/python", "-m", "pip", "install", "--no-cache-dir",
             "--only-binary=:all:", "--require-hashes", "-r", "requirements.txt"
    end

    system libexec/"bin/python", "-m", "pip", "install", "--no-cache-dir",
           "--no-deps", buildpath/"blueboxctl-#{version}-py3-none-any.whl"

    bin.install_symlink libexec/"bin/blueboxctl"
  end

  def caveats
    <<~EOS
      Research preview: run only your own trusted scripts.
      Live runs need a one-time Google Cloud setup (see the README); --dry-run and --simulate work at once.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/blueboxctl --version")
    assert_match "Nothing was sent to the cloud",
                 shell_output("#{bin}/blueboxctl run example:split --tasks 3 --timeout 1m --dry-run")
  end
end
