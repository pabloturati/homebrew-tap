class Blueboxctl < Formula
  desc "Run one Python script on short-lived Google Cloud compute"
  homepage "https://github.com/pabloturati/blueboxctl"
  url "https://github.com/pabloturati/blueboxctl/releases/download/v0.2.0/blueboxctl-0.2.0-py3-none-any.whl",
      using: :nounzip
  sha256 "51d0cddbca5d141c26432d651caea29eab854960b2fa4235b3a4b9f774e4df22"
  license "Apache-2.0"

  depends_on :macos
  depends_on "python@3.14"

  resource "requirements" do
    url "https://github.com/pabloturati/blueboxctl/releases/download/v0.2.0/requirements.txt",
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
