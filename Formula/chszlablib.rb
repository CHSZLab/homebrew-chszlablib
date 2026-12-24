class Chszlablib < Formula
  desc "Python library for large-scale graph algorithms"
  homepage "https://github.com/CHSZLab/CHSZLabLib"
  url "https://github.com/CHSZLab/CHSZLabLib/archive/refs/tags/v0.6.3.tar.gz"
  sha256 "e002cf6fe8877ae9e06deab99312b6674f113ab1f9a2083a7c494c471d33df8d"
  license "MIT"

  depends_on "numpy"
  depends_on "python@3.14"

  on_macos do
    depends_on macos: :sequoia # the macOS wheels target macOS 15.0

    on_arm do
      resource "chszlablib-whl" do
        url "https://files.pythonhosted.org/packages/31/34/446fa15f7e52d80d9e40f414c8d6e6db8fb5ee129de4fba4f0f2e2a9f396/chszlablib-0.6.3-cp314-cp314-macosx_15_0_arm64.whl", using: :nounzip
        sha256 "b53c97662e2c7b6693260eb7224e06fd07758ac42d806742a54a031f48e79c86"
      end
    end
  end

  on_linux do
    on_intel do
      resource "chszlablib-whl" do
        url "https://files.pythonhosted.org/packages/69/a3/057afcaa2aad16c7a30a7425da4a333b25c40b4ab57ddf410b83373ff8d2/chszlablib-0.6.3-cp314-cp314-manylinux_2_27_x86_64.manylinux_2_28_x86_64.whl", using: :nounzip
        sha256 "48c8989fe56ab71cee3ebfba570436bf5d71c632c45f580116cb7031fe7bf302"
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
