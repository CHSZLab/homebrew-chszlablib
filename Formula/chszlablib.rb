class Chszlablib < Formula
  desc "Python library for large-scale graph algorithms"
  homepage "https://github.com/CHSZLab/CHSZLabLib"
  url "https://github.com/CHSZLab/CHSZLabLib/archive/refs/tags/v0.6.4.tar.gz"
  sha256 "3335c45ac72989d618d1813da3743109fd29a72142566c7ee30c60b97a7ea2ba"
  license "MIT"

  depends_on "numpy"
  depends_on "python@3.14"

  on_macos do
    depends_on macos: :sequoia # the macOS wheels target macOS 15.0

    on_arm do
      resource "chszlablib-whl" do
        url "https://files.pythonhosted.org/packages/a3/0a/2f35b8c6bf76b86c2927029a327ea63ad6aa6dead7755aacd576f929079c/chszlablib-0.6.4-cp314-cp314-macosx_15_0_arm64.whl", using: :nounzip
        sha256 "65a2b03f65e627287637d180a50c00c1503e1eea8ab0aa7720e2952edc194d1f"
      end
    end
  end

  on_linux do
    on_intel do
      resource "chszlablib-whl" do
        url "https://files.pythonhosted.org/packages/d7/92/5707bd4e773639b490bfc3d03ad63170da0d8b714aade471fe99fa7e64fd/chszlablib-0.6.4-cp314-cp314-manylinux_2_27_x86_64.manylinux_2_28_x86_64.whl", using: :nounzip
        sha256 "5c86488dfe9db7e2239324a34cbbda20f58c611228abf6dac620475e06688450"
      end
    end
  end

  def python3
    which("python3.14")
  end

  def install
    site_packages = Language::Python.site_packages(python3)
    ENV.prepend_create_path "PYTHONPATH", prefix/site_packages

    resource("chszlablib-whl").stage do
      whl = Pathname.pwd.children.first
      system python3, "-m", "pip", "install",
             "--verbose", "--no-deps", "--ignore-installed",
             "--prefix=#{prefix}", whl
    end
  end

  test do
    system python3, "-c", <<~PYTHON
      import chszlablib
      G = chszlablib.Graph(5)
      G.add_edge(0, 1)
      G.add_edge(1, 2)
      G.finalize()
      assert G.num_nodes == 5
      assert G.num_edges == 2
    PYTHON
  end
end
