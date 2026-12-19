return {
  "MeanderingProgrammer/render-markdown.nvim",
  ft = { "markdown" },
  -- The cursor line shows raw text, so rendering stays on in insert mode.
  opts = { render_modes = true },
  config = function(_, opts)
    require("render-markdown").setup(opts)
    Snacks.toggle({
      name = "Render Markdown",
      get = require("render-markdown").get,
      set = require("render-markdown").set,
    }):map("<leader>um")
  end,
}
