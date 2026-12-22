# nvim-config


`
git clone https://github.com/sebdei/nvim-config "${XDG_CONFIG_HOME:-$HOME/.config}"/nvim
`

## Todo
- make look and feel of fzf-lua picker overall better. Name of the files should be better visible. i.e. `grr` is overwhelming when there are many callers
- set up nvim-dap to debug the LoyJoy backends (must look into it myself)

  What is possible: the three Quarkus dev backends from `scripts/dev.sh` in
  loyjoy/loyjoy already expose remote debug ports – manager `5005`, runtime
  `5006`, admin `5007`. nvim-dap (plus a Java adapter, e.g. wired into the
  already-configured jdtls) can attach to any of them, all while Quarkus dev
  mode keeps live-reloading as you edit. So you can set breakpoints, inspect
  variables and step through the Java backend code in nvim. Attaching to a
  frontend (TypeScript/Vue dev server on 8084/8081/8080) needs a separate JS
  adapter as a second step.
