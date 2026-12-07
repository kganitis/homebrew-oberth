class Oberth < Formula
  desc "Local console for every project on your Mac"
  homepage "https://github.com/kganitis/oberth"
  url "https://github.com/kganitis/oberth/archive/refs/tags/v0.10.0.tar.gz"
  sha256 "0000000000000000000000000000000000000000000000000000000000000000"
  license "MIT"
  head "https://github.com/kganitis/oberth.git", branch: "main"

  depends_on :macos
  depends_on "node"

  def install
    libexec.install Dir["*"]
    cd libexec do
      system "npm", "ci", "--omit=dev", "--no-audit", "--no-fund"
    end
    # Oberth runs its TypeScript directly with Node: no build step. The variables tell it it was installed with
    # Homebrew, where it lives and which Node runs it, so what `oberth setup` registers survives upgrades.
    (bin/"oberth").write <<~SH
      #!/bin/sh
      export OBERTH_BREW=1 OBERTH_HOME="#{opt_libexec}" OBERTH_NODE_BIN="#{Formula["node"].opt_bin}"
      export OBERTH_SERVICE_LOG="#{var}/log/oberth.log"
      exec "#{Formula["node"].opt_bin}/node" "#{opt_libexec}/scripts/oberth.ts" "$@"
    SH
  end

  def caveats
    <<~EOS
      To finish installing, run:
        oberth setup
      It asks which folder holds your projects, builds the menu bar app, registers
      Oberth's MCP server with Claude Code, and starts Oberth with brew services.
      The dashboard is then on http://127.0.0.1:7777/.

      After `brew upgrade oberth`, run `oberth setup` again to rebuild the menu bar app.
      If something doesn't work: oberth doctor
    EOS
  end

  service do
    run [Formula["node"].opt_bin/"node", opt_libexec/"service/main.ts"]
    working_dir opt_libexec
    environment_variables PATH: std_service_path_env, OBERTH_BREW: "1", OBERTH_SERVICE_LOG: var/"log/oberth.log"
    keep_alive true
    log_path var/"log/oberth.log"
    error_log_path var/"log/oberth.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/oberth --version")

    # the service starts and answers, with a state folder and ports of its own
    port = free_port
    state = testpath/"state"
    state.mkpath
    (testpath/"projects/app").mkpath
    (testpath/"projects/app/index.html").write "<h1>app</h1>"
    (state/"config.json").write <<~JSON
      { "roots": ["#{testpath}/projects"], "port": #{port}, "proxyPort": #{free_port}, "assistant": "none" }
    JSON
    pid = spawn({ "OBERTH_STATE_DIR" => state.to_s }, Formula["node"].opt_bin/"node", opt_libexec/"service/main.ts",
                [:out, :err] => (testpath/"service.log").to_s)
    begin
      status = ""
      30.times do
        sleep 1
        status = shell_output("curl -s http://127.0.0.1:#{port}/api/status || true")
        break if status.include?("version")
      end
      assert_match version.to_s, status
      assert_match "app", shell_output("curl -s http://127.0.0.1:#{port}/api/projects")
    ensure
      Process.kill("TERM", pid)
      Process.wait(pid)
    end
  end
end
