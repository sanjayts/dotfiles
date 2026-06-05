-- Custom diagnostic format function shared by both diagnostics sources
local function diagnostic_format(item, picker)
  local ret = {}
  local diag = item.item

  -- 1. Severity icon
  if item.severity then
    vim.list_extend(ret, Snacks.picker.format.severity(item, picker))
  end

  -- 2. Filename with position (moved to front)
  vim.list_extend(ret, Snacks.picker.format.filename(item, picker))
  ret[#ret + 1] = { " " }

  -- 3. Diagnostic message
  local message = diag.message
  ret[#ret + 1] = { message }
  Snacks.picker.highlight.markdown(ret)

  -- 4. Source and code (if available)
  if diag.source then
    ret[#ret + 1] = { " " }
    ret[#ret + 1] = { diag.source, "SnacksPickerDiagnosticSource" }
  end
  if diag.code then
    ret[#ret + 1] = { " " }
    ret[#ret + 1] = { ("(%s)"):format(diag.code), "SnacksPickerDiagnosticCode" }
  end

  return ret
end

local diagnostic_win = {
  list = {
    wo = {
      wrap = true,
    },
  },
}

-- Override the file previewer so the preview-pane title shows the path
-- relative to $HOME / cwd instead of just the basename. Snacks's title
-- template ({preview}) resolves to item.preview_title or item.title or the
-- basename; setting preview_title here flows through to the layout title.
-- Runs after Snacks setup so Snacks.picker.preview is available.
local function override_preview_title()
  if not (Snacks and Snacks.picker and Snacks.picker.preview) then return end
  local orig = Snacks.picker.preview.file
  Snacks.picker.preview.file = function(ctx)
    if ctx.item and ctx.item.file and not ctx.item.preview_title then
      ctx.item.preview_title = vim.fn.fnamemodify(ctx.item.file, ":~:.")
    end
    return orig(ctx)
  end
end

return {
  {
    "folke/snacks.nvim",
    config = function(_, opts)
      require("snacks").setup(opts)
      override_preview_title()
    end,
    opts = {
      -- Bigfile thresholds: disable heavy features (treesitter, LSP) above these
      -- Default was 1.5MB/1000 chars -- raised to handle normal large files
      -- without freezing on truly huge ones
      bigfile = {
        size = 1024 * 1024 * 5, -- 5MB
        line_length = 5000, -- catches minified files but not normal JSON
      },
      -- Floating terminal by default
      terminal = {
        win = {
          style = "float",
        },
      },
      picker = {
        -- Near-full-screen picker so both list and preview get more room.
        -- Default is width=0.8; bumping to 0.98 grows the absolute width of
        -- the list (and the preview) without changing their ratio -- avoids
        -- truncated paths in long monorepo paths like crates/foo/.../bar.rs.
        layout = { preset = "big" },
        layouts = {
          big = {
            layout = {
              box = "horizontal",
              width = 0.98,
              height = 0.95,
              {
                box = "vertical",
                border = "rounded",
                title = "{title} {live} {flags}",
                { win = "input", height = 1, border = "bottom" },
                { win = "list", border = "none" },
              },
              { win = "preview", title = "{preview}", border = "rounded", width = 0.5 },
            },
          },
        },
        -- Allow longer paths in the list before truncation kicks in.
        formatters = {
          file = { truncate = 80 },
        },
        -- Tab cycles between input, file list, and preview pane
        win = {
          input = {
            keys = {
              ["<Tab>"] = { "cycle_win", mode = { "i", "n" } },
            },
          },
          list = {
            keys = {
              ["<Tab>"] = "cycle_win",
            },
          },
          preview = {
            keys = {
              ["<Tab>"] = "cycle_win",
            },
          },
        },
        sources = {
          -- Show hidden files in file picker
          files = {
            hidden = true,
          },
          grep = {
            hidden = true,
          },
          -- <leader>sd: workspace diagnostics
          diagnostics = {
            format = diagnostic_format,
            win = diagnostic_win,
          },
          -- <leader>sD: buffer diagnostics
          diagnostics_buffer = {
            format = diagnostic_format,
            win = diagnostic_win,
          },
        },
      },
    },
  },
}
