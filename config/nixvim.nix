{
  lib,
  pkgs,
  ...
}:
{
  # Space as leader
  globals.mapleader = " ";

  vimAlias = true;

  opts = {
    # show line numbers
    number = true;

    # default tabs to 2 spaces
    tabstop = 2;
    shiftwidth = 2;

    # case insensitive search unless i use a capital letter
    ignorecase = true;
    smartcase = true;

    # start searching while i type
    incsearch = true;

    # begin scrolling before cursor hits the very bottom of the buffer
    scrolloff = 5;

    # single-line mouse wheel steps for smoother scrolling (default ver:3)
    mousescroll = "ver:1,hor:1";

    # reduce time before hover diagnostics appear
    updatetime = 300;

    # automatically read files when changed outside of neovim
    # useful when Claude Code modifies files in a separate tmux pane
    autoread = true;

    # always write by truncating the original file rather than the
    # rename-then-write-new strategy; prevents tmp files from briefly
    # appearing on disk and confusing file watchers (e.g. Astro's glob-loader)
    backupcopy = "yes";
  };

  clipboard = {
    # Always yank to system clipboard
    # This should pass through tmux + OSC52 when SSHed into dev machine
    register = "unnamedplus";
  };

  colorschemes.catppuccin.enable = true;

  plugins.better-escape = {
    enable = true;
    settings = {
      timeout = 200;
      default_mappings = false;
      mappings = {
        i = {
          j = {
            k = "<Esc>";
          };
          k = {
            j = "<Esc>";
          };
        };
      };
    };
  };

  plugins.cmp = {
    enable = true;
    settings.sources = [
      { name = "nvim_lsp"; }
      { name = "path"; }
      { name = "buffer"; }
    ];
    settings.mapping = {
      __raw = ''
        cmp.mapping.preset.insert({
          ['<C-b>'] = cmp.mapping.scroll_docs(-4),
          ['<C-f>'] = cmp.mapping.scroll_docs(4),
          ['<C-n>'] = cmp.mapping.select_next_item(),
          ['<C-p>'] = cmp.mapping.select_prev_item(),
          ['<C-Space>'] = cmp.mapping.complete(),
          ['<C-e>'] = cmp.mapping.abort(),
          ['<CR>'] = cmp.mapping.confirm({ select = true }),
        })
      '';
    };
  };
  plugins.aerial = {
    enable = true;
    # make symbols outline per-window, not per-buffer
    settings.attach_mode = "global";
  };
  plugins.conform-nvim = {
    enable = true;

    settings = {
      formatters_by_ft = {
        "_" = [ "trim_whitespace" ];
        # gleam format runs through the LSP. A table with only lsp_format keeps
        # the "_" trim_whitespace fallback from shadowing it.
        gleam = {
          lsp_format = "prefer";
        };
        go = [
          "goimports"
          "golines"
          "gofmt"
          "gofumpt"
        ];
        javascript = {
          __unkeyed-1 = "prettierd";
          __unkeyed-2 = "prettier";
          stop_after_first = true;
        };
        typescript = {
          __unkeyed-1 = "prettierd";
          __unkeyed-2 = "prettier";
          stop_after_first = true;
        };
        typescriptreact = {
          __unkeyed-1 = "prettierd";
          __unkeyed-2 = "prettier";
          stop_after_first = true;
        };
        javascriptreact = {
          __unkeyed-1 = "prettierd";
          __unkeyed-2 = "prettier";
          stop_after_first = true;
        };
        json = [ "jq" ];
        lua = [ "stylua" ];
        nix = [ "nixfmt" ];
        python = [
          "isort"
          "black"
        ];
        rust = [ "rustfmt" ];
        sh = [
          "shellcheck"
          "shellharden"
          "shfmt"
        ];
        terraform = [ "terraform_fmt" ];
      };
      formatters = {
        nixfmt = {
          command = "${lib.getExe pkgs.nixfmt}";
        };
        black = {
          command = "${lib.getExe pkgs.black}";
        };
        goimports = {
          command = "${lib.getExe' pkgs.gotools "goimports"}";
        };
        isort = {
          command = "${lib.getExe pkgs.isort}";
        };
        jq = {
          command = "${lib.getExe pkgs.jq}";
        };
        prettierd = {
          command = "${lib.getExe pkgs.prettierd}";
        };
        stylua = {
          command = "${lib.getExe pkgs.stylua}";
        };
        shellcheck = {
          command = "${lib.getExe pkgs.shellcheck}";
        };
        shfmt = {
          command = "${lib.getExe pkgs.shfmt}";
        };
        shellharden = {
          command = "${lib.getExe pkgs.shellharden}";
        };
      };
      format_on_save = ''
        function(bufnr)
          -- Only allow auto-format for languages with standard formatters
          local allowed_filetypes = {
            "gleam",     -- gleam format is the only style
            "go",        -- gofmt is the standard
            "rust",      -- rustfmt is the standard
            "nix",       -- alejandra/nixfmt are standard
            "terraform", -- terraform fmt is the standard
            "python",    -- black/isort are widely accepted standards
            "lua",       -- stylua is widely accepted for neovim configs
          }

          if not vim.tbl_contains(allowed_filetypes, vim.bo[bufnr].filetype) then
            return
          end

          -- Disable with a global or buffer-local variable
          if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
            return
          end

          -- Disable autoformat for files in a certain path
          local bufname = vim.api.nvim_buf_get_name(bufnr)
          if bufname:match("/node_modules/") then
            return
          end
          return { timeout_ms = 1000, lsp_fallback = true }
        end
      '';
    };
  };
  plugins.gitsigns = {
    enable = true;
    settings = {
      on_attach = ''
        function(bufnr)
          local gitsigns = require('gitsigns')

          local function map(mode, l, r, opts)
            opts = opts or {}
            opts.buffer = bufnr
            vim.keymap.set(mode, l, r, opts)
          end

          -- Navigation
          map('n', ']c', function()
            if vim.wo.diff then
              vim.cmd.normal({']c', bang = true})
            else
              gitsigns.nav_hunk('next')
            end
          end, {desc = 'Next git change'})

          map('n', '[c', function()
            if vim.wo.diff then
              vim.cmd.normal({'[c', bang = true})
            else
              gitsigns.nav_hunk('prev')
            end
          end, {desc = 'Previous git change'})

          -- Actions
          map('n', '<leader>hs', gitsigns.stage_hunk, {desc = 'Stage hunk'})
          map('n', '<leader>hr', gitsigns.reset_hunk, {desc = 'Reset hunk'})
          map('v', '<leader>hs', function() gitsigns.stage_hunk {vim.fn.line('.'), vim.fn.line('v')} end, {desc = 'Stage hunk'})
          map('v', '<leader>hr', function() gitsigns.reset_hunk {vim.fn.line('.'), vim.fn.line('v')} end, {desc = 'Reset hunk'})
          map('n', '<leader>hS', gitsigns.stage_buffer, {desc = 'Stage buffer'})
          map('n', '<leader>hu', gitsigns.undo_stage_hunk, {desc = 'Undo stage hunk'})
          map('n', '<leader>hR', gitsigns.reset_buffer, {desc = 'Reset buffer'})
          map('n', '<leader>hp', gitsigns.preview_hunk, {desc = 'Preview hunk'})
          map('n', '<leader>hb', function() gitsigns.blame_line{full=true} end, {desc = 'Blame line'})
          map('n', '<leader>tb', gitsigns.toggle_current_line_blame, {desc = 'Toggle blame'})
          map('n', '<leader>hd', gitsigns.diffthis, {desc = 'Diff this'})
          map('n', '<leader>hD', function() gitsigns.diffthis('~') end, {desc = 'Diff this ~'})
          map('n', '<leader>td', gitsigns.toggle_deleted, {desc = 'Toggle deleted'})

          -- Text object
          map({'o', 'x'}, 'ih', ':<C-U>Gitsigns select_hunk<CR>', {desc = 'Select git hunk'})
        end
      '';
    };
  };
  plugins.gitportal = {
    enable = true;
    settings = {
      always_include_current_line = true;
      always_use_commit_hash_in_url = true;
      default_remote = "origin";
    };
  };
  plugins.indent-blankline = {
    enable = true;
    settings.scope.enabled = true;
  };
  plugins.lualine.enable = true;
  plugins.lsp = {
    enable = true;
    servers = {
      nixd.enable = true;
      ruby_lsp = {
        enable = true;
      };
      gopls.enable = true;
      # gleam lsp ships inside the gleam binary. Use whichever gleam the
      # project's devshell puts on PATH so the LSP matches the compiler.
      gleam = {
        enable = true;
        package = null;
      };
      terraformls.enable = true;
      rust_analyzer = {
        enable = true;
        installCargo = true;
        installRustc = true;
      };
      ts_ls.enable = true;
      bashls = {
        enable = true;
        # Only use for diagnostics, not formatting
        onAttach.function = ''
          client.server_capabilities.documentFormattingProvider = false
          client.server_capabilities.documentRangeFormattingProvider = false
        '';
      };
    };
    keymaps = {
      extra = [
        {
          key = "<leader>l";
          action = "";
          options.desc = "+lsp";
        }
        {
          mode = "n";
          key = "<leader>li";
          action = "<cmd>LspInfo<cr>";
          options.desc = "Show LSP info";
        }
        {
          mode = "n";
          key = "<leader>ll";
          action.__raw = "function() vim.lsp.codelens.refresh() end";
          options.desc = "LSP CodeLens refresh";
        }
        {
          mode = "n";
          key = "<leader>lL";
          action.__raw = "function() vim.lsp.codelens.run() end";
          options.desc = "LSP CodeLens run";
        }
        {
          mode = "n";
          key = "<leader>ld";
          action.__raw = "function() vim.diagnostic.open_float() end";
          options.desc = "Show diagnostics in floating window";
        }
        {
          mode = "n";
          key = "<leader>ls";
          action.__raw = "function() Snacks.picker.lsp_symbols({ tree = true }) end";
          options.desc = "LSP symbols tree";
        }
      ];

      lspBuf = {
        "<leader>la" = {
          action = "code_action";
          desc = "LSP code action";
        };

        gd = {
          action = "definition";
          desc = "Go to definition";
        };

        gI = {
          action = "implementation";
          desc = "Go to implementation";
        };

        gy = {
          action = "type_definition";
          desc = "Go to type definition";
        };

        grr = {
          action = "references";
          desc = "Go to references";
        };

        grn = {
          action = "rename";
          desc = "Rename symbol";
        };

        K = {
          action = "hover";
          desc = "LSP hover";
        };

        "<leader>i" = {
          action = "hover";
          desc = "LSP hover";
        };
      };
    };
  };
  plugins.neo-tree = {
    enable = true;
    settings = {
      filesystem = {
        follow_current_file.enabled = true;
        use_libuv_file_watcher = true;
      };
      log_level = "error";
    };
  };
  plugins.none-ls = {
    enable = true;
    sources.diagnostics.codespell.enable = true;
  };
  plugins.oil = {
    enable = true;
  };
  plugins.precognition = {
    enable = true;
    settings = {
      startVisible = false;
    };
  };
  plugins.rainbow-delimiters.enable = true;
  plugins.markview = {
    enable = true;
    # Markview's custom list wrapping inserts virtual indentation at raw-text
    # wrap boundaries. Concealed link destinations make those boundaries
    # diverge from the rendered text and can strand punctuation far to the
    # right. Let Neovim's native list-aware breakindent handle it instead.
    settings.markdown.list_items.wrap = false;
    settings.markdown.block_quotes.wrap = false;
    # The comment parser reads RFD review notes like `<!-- SEED (Paul, Evan):`
    # as TODO(user) tags and badges them. Leave comments as plain text.
    settings.comment.enable = false;
    # add_padding swaps a list item's real indent for (level+1)*shift_width
    # columns of virtual space, so breakindent (which only sees the raw
    # text) hangs wrapped lines left of the rendered bullet text. Render
    # bullets at their real column instead.
    settings.markdown.list_items = {
      marker_minus.add_padding = false;
      marker_plus.add_padding = false;
      marker_star.add_padding = false;
      marker_dot.add_padding = false;
      marker_parenthesis.add_padding = false;
    };
  };
  # On-demand distraction-free prose, toggled with <leader>z. Floats the
  # current buffer at a fixed reading width with a dimmed backdrop. Unlike
  # true-zen/NoNeckPain it doesn't create real side split windows, so there
  # are no empty panes to accidentally navigate into.
  plugins.zen-mode = {
    enable = true;
    settings = {
      window = {
        width = 100;
        options = {
          # Pin signcolumn so markdown rendering signs don't reflow
          # text on insert↔normal transitions; drop line numbers for focus.
          signcolumn = "yes";
          number = false;
          relativenumber = false;
        };
      };
    };
  };
  plugins.snacks = {
    enable = true;
    settings.picker.enable = true;
    settings.image = {
      enabled = true;
      # Render PDFs at 2x retina-ish density. Skip -trim so the typeset
      # page margins are preserved as natural page padding, then add a
      # solid-color border in the editor bg for breathing room around
      # the page itself.
      convert.magick.pdf = [
        "-density"
        384
        "{src}[{page}]"
        "-background"
        "white"
        "-alpha"
        "remove"
        "-bordercolor"
        "#1E1E2E"
        "-border"
        "200x200"
      ];
    };
  };
  plugins.treesitter = {
    enable = true;
    highlight.enable = true;
    indent.enable = true;
  };
  plugins.treesitter-context = {
    enable = true;
  };
  plugins.trouble.enable = true;
  plugins.tmux-navigator.enable = true;
  plugins.web-devicons.enable = true;
  plugins.which-key.enable = true;

  extraPackages = with pkgs; [
    imagemagick
    ghostscript
  ];

  extraPlugins = [
    pkgs.vimPlugins.guess-indent-nvim
  ];

  extraConfigLua = ''
    require("guess-indent").setup({})

    -- snacks.image.util.fit converts PDF pixel dims into a "logical" size by
    -- dividing by the rendered DPI and multiplying by 96. The result is small
    -- enough to skip the scale-down branch, leaving PDFs rendered at a fixed
    -- tiny size regardless of pane size. Strip opts.info so fit always uses
    -- raw pixel dimensions and overflows the pane → scales to fit.
    do
      local util = require("snacks.image.util")
      local orig_fit = util.fit
      function util.fit(file, cells, opts)
        opts = vim.deepcopy(opts or {})
        opts.info = nil
        return orig_fit(file, cells, opts)
      end
    end

    -- Rex can't draw kitty graphics unicode placeholders yet (the cells show
    -- raw U+10EEEE), and its direct placements land in the window's corner.
    -- Mark it unsupported so snacks doesn't fall back to the generic tmux/ssh
    -- profile. Doc rendering doesn't consult that flag (it would open an
    -- empty float on image lines), so skip attaching too. Flip to
    -- supported + placeholders once Rex supports them.
    table.insert(Snacks.image.terminal.envs(), {
      name = "rex",
      terminal = "rex",
      supported = false,
    })
    do
      local doc = require("snacks.image.doc")
      local attach = doc.attach
      function doc.attach(buf)
        if Snacks.image.terminal.env().supported == false then
          return
        end
        return attach(buf)
      end
    end

    -- tmux-navigator for rigs that live in Rex instead of tmux. Rex hands
    -- ctrl+hjkl to nvim when nvim is in the foreground (see rex.nix in
    -- nix-config), so nvim has to pass the key back at its edge splits, the
    -- way the plugin calls tmux select-pane. The plugin's own mappings are
    -- switched off here, before its plugin/ file loads after init.lua.
    --
    -- `rex do pane.focus.*` asks Rex.app itself to move, which is what moves
    -- the focus on screen; `rex focus` would only move the server's.
    if vim.env.REX_SESSION and not vim.env.TMUX then
      vim.g.tmux_navigator_no_mappings = 1
      local rex = vim.env.REX_BIN_DIR and (vim.env.REX_BIN_DIR .. "/rex") or "rex"
      for key, dir in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
        vim.keymap.set("n", "<C-" .. key .. ">", function()
          local win = vim.api.nvim_get_current_win()
          vim.cmd.wincmd(key)
          if vim.api.nvim_get_current_win() == win then
            vim.system({ rex, "do", "pane.focus." .. dir })
          end
        end, { silent = true, desc = "Window " .. dir .. ", then Rex block" })
      end
    end

    -- vimux, for Rex. <leader>v prompts for a shell command and runs it in a
    -- runner pane; <CR> saves everything and reruns the last one. The runner
    -- is the nearest bare shell in nvim's Rex window (one whose shell is its
    -- own foreground process, so nothing else is there to catch the
    -- keystrokes), or a new split below nvim when there isn't one. The pane
    -- and command are remembered per nvim session; the prompt's history
    -- (Up/Down) lives in shada like any input().
    if vim.env.REX_SESSION and vim.env.REX_BLOCK then
      local rex = vim.env.REX_BIN_DIR and (vim.env.REX_BIN_DIR .. "/rex") or "rex"
      local runner = { block = nil, cmd = nil }

      local function rex_call(args)
        local res = vim.system(vim.list_extend({ rex }, args), { text = true }):wait()
        if res.code ~= 0 then
          return nil, vim.trim(res.stderr or "")
        end
        return res.stdout
      end

      local function rex_json(args)
        local out, err = rex_call(args)
        if not out then
          return nil, err
        end
        local ok, decoded = pcall(vim.json.decode, out)
        return ok and decoded or nil
      end

      -- Bare means a shell sitting at its prompt: the pane's own process is
      -- in the foreground, and it's a shell. A pane started straight into a
      -- program (`rex split -- top`) also has child == foreground.
      local shells = { bash = true, dash = true, fish = true, ksh = true, nu = true, sh = true, zsh = true }
      local function is_bare(block)
        local p = rex_json({ "block", "call", "-b", block, "process" })
        if not (p and type(p.child) == "table" and type(p.foreground) == "table") then
          return false
        end
        return p.child.pid == p.foreground.pid and shells[p.foreground.name] == true
      end

      -- block_id -> {x, y, w, h} for every pane in the Rex window holding nvim.
      local function sibling_rects()
        local s = rex_json({ "session", "inspect", vim.env.REX_SESSION, "--json" })
        for _, win in ipairs(s and s.windows or {}) do
          local rects = {}
          local function walk(node)
            if type(node) ~= "table" then
              return
            end
            if node.block_id and node.rect then
              rects[node.block_id] = node.rect
            end
            if node.split then
              walk(node.split.before)
              walk(node.split.after)
            end
          end
          for _, layer in ipairs(win.layers or {}) do
            walk(layer.layout)
          end
          if rects[vim.env.REX_BLOCK] then
            return rects
          end
        end
        return {}
      end

      -- Nearest by the gap between edges (touching panes score 0), then by
      -- distance between centers.
      local function nearest_bare_shell()
        local rects = sibling_rects()
        local me = rects[vim.env.REX_BLOCK]
        if not me then
          return nil
        end
        local candidates = {}
        for id, r in pairs(rects) do
          if id ~= vim.env.REX_BLOCK then
            local gap = math.max(0, r[1] - (me[1] + me[3]), me[1] - (r[1] + r[3]))
              + math.max(0, r[2] - (me[2] + me[4]), me[2] - (r[2] + r[4]))
            local cx = (r[1] + r[3] / 2) - (me[1] + me[3] / 2)
            local cy = (r[2] + r[4] / 2) - (me[2] + me[4] / 2)
            table.insert(candidates, { id = id, gap = gap, dist = cx * cx + cy * cy })
          end
        end
        table.sort(candidates, function(a, b)
          if a.gap ~= b.gap then
            return a.gap < b.gap
          end
          return a.dist < b.dist
        end)
        for _, c in ipairs(candidates) do
          if is_bare(c.id) then
            return c.id
          end
        end
      end

      local function runner_block()
        if runner.block and sibling_rects()[runner.block] then
          return runner.block
        end
        runner.block = nearest_bare_shell()
        if not runner.block then
          local created = rex_json({
            "split", "-b", vim.env.REX_BLOCK, "--split=below", "--ratio", "30",
            "--focus=false", "-c", vim.fn.getcwd(), "--json",
          })
          runner.block = created and created.block_ids and created.block_ids[1]
        end
        return runner.block
      end

      local function run(cmd)
        local block = runner_block()
        if not block then
          vim.notify("rex runner: couldn't find or create a pane", vim.log.levels.ERROR)
          return
        end
        if not is_bare(block) then
          vim.notify("rex runner: pane is busy, not typing into it", vim.log.levels.WARN)
          return
        end
        runner.cmd = cmd
        local ok, err = rex_call({ "send", "-b", block, "--", cmd })
        if ok then
          ok, err = rex_call({ "send-key", "-b", block, "enter" })
        end
        if not ok then
          vim.notify("rex runner: " .. err, vim.log.levels.ERROR)
        end
      end

      local function prompt()
        local cmd = vim.fn.input({
          prompt = "Run: ",
          default = runner.cmd or "",
          completion = "shellcmd",
          cancelreturn = "",
        })
        if cmd ~= "" then
          vim.cmd("silent! wall")
          run(cmd)
        end
      end

      vim.api.nvim_create_user_command("RexRun", function(opts)
        if opts.args == "" then
          prompt()
        else
          run(opts.args)
        end
      end, { nargs = "*", complete = "shellcmd", desc = "Run a command in the Rex runner pane" })

      vim.keymap.set("n", "<leader>v", prompt, { desc = "Run command in Rex runner" })
      -- Only in ordinary file buffers: quickfix, oil, the cmdline window and
      -- friends keep their own <CR>.
      vim.keymap.set("n", "<CR>", function()
        if vim.bo.buftype ~= "" then
          return "<CR>"
        end
        vim.schedule(function()
          vim.cmd("silent! wall")
          if runner.cmd then
            run(runner.cmd)
          else
            prompt()
          end
        end)
        return ""
      end, { expr = true, desc = "Save all and rerun last Rex runner command" })
    end

    -- Snacks keys converted images by src + page, without considering the
    -- source mtime. It also keeps decoded images in memory, so reloading a
    -- Markdown buffer still reuses an old SVG or PDF. Track the local files
    -- behind placements and rebuild their images when they change on disk.
    do
      local uv = vim.uv or vim.loop
      local convert = require("snacks.image.convert")
      local image = require("snacks.image.image")
      local placement = require("snacks.image.placement")
      local cache_dir = Snacks.image.config.cache
      local tracked = {}

      local function source(src)
        local file, page = convert.get_page(src)
        if convert.is_uri(file) then
          return
        end
        return convert.norm(file), page
      end

      local function stamp(stat)
        return stat
          and table.concat({ stat.mtime.sec, stat.mtime.nsec, stat.size }, ":")
          or nil
      end

      local function newer(a, b)
        return a.mtime.sec > b.mtime.sec
          or (a.mtime.sec == b.mtime.sec and a.mtime.nsec > b.mtime.nsec)
      end

      local function prefix(file, page)
        local base = vim.fn.fnamemodify(file, ":t:r"):gsub("[^%w%.]+", "-")
        return vim.fn.sha256(file .. page):sub(1, 8) .. "-" .. base
      end

      local function invalidate(file, page)
        local pattern = cache_dir .. "/" .. prefix(file, page) .. ".*"
        for _, cached in ipairs(vim.fn.glob(pattern, false, true)) do
          vim.fn.delete(cached)
        end
      end

      -- Avoid a stale cache hit the first time an image is opened in this
      -- Neovim process. This also covers image buffers outside documents.
      local image_new = image.new
      function image.new(src)
        local file, page = source(src)
        local source_stat = file and uv.fs_stat(file) or nil
        if source_stat then
          local pattern = cache_dir .. "/" .. prefix(file, page) .. ".*"
          for _, cached in ipairs(vim.fn.glob(pattern, false, true)) do
            local cached_stat = uv.fs_stat(cached)
            if cached_stat and newer(source_stat, cached_stat) then
              invalidate(file, page)
              image.clear()
              break
            end
          end
        end
        return image_new(src)
      end

      local placement_new = placement.new
      function placement.new(buf, src, opts)
        local ret = placement_new(buf, src, opts)
        local file = source(src)
        if file then
          tracked[file] = tracked[file] or {
            stamp = stamp(uv.fs_stat(file)),
            placements = setmetatable({}, { __mode = "k" }),
          }
          tracked[file].placements[ret] = true
        end
        return ret
      end

      local function refresh(file, entry, current_stamp)
        local placements = {}
        for p in pairs(entry.placements) do
          if not p.closed and vim.api.nvim_buf_is_valid(p.buf) then
            table.insert(placements, p)
            local _, page = source(p.img.src)
            invalidate(file, page)
            if p.img._convert and not p.img._convert:done() then
              p.img._convert:abort()
            end
          end
        end

        entry.stamp = current_stamp
        if #placements == 0 then
          return
        end

        image.clear()
        for _, p in ipairs(placements) do
          local src = p.img.src
          p.img:del(p.id)
          p.img = image.new(src)
          p.img:place(p)
          p._state = nil
          if p.img:ready() then
            local current = p
            vim.schedule(function()
              current:update()
            end)
          end
        end
      end

      local function refresh_changed_images()
        for file, entry in pairs(tracked) do
          local current_stamp = stamp(uv.fs_stat(file))
          if current_stamp and current_stamp ~= entry.stamp then
            refresh(file, entry, current_stamp)
          end
        end
      end

      vim.api.nvim_create_autocmd({
        "FocusGained",
        "BufEnter",
        "CursorHold",
        "CursorHoldI",
      }, {
        group = vim.api.nvim_create_augroup("snacks.image.refresh", { clear = true }),
        callback = refresh_changed_images,
      })
    end

    -- Treat .mdx files as markdown for syntax highlighting
    vim.filetype.add({
      extension = {
        mdx = "markdown",
      },
    })

    -- Prose-friendly soft-wrap for typst (and markdown). Paragraphs are one
    -- long line each, so never hard-wrap while typing: textwidth=0 and no 't'
    -- in formatoptions (markdown's ftplugin adds it back). gq still works.
    --
    -- Continuation lines hang under their text: list:-1 indents by the
    -- 'formatlistpat' match, and shift:-2 pulls the 2-column showbreak glyph
    -- back into that indent so wrapped text lines up exactly with the text
    -- above it. The glyph lands under the bullet (or at column 0 for plain
    -- paragraphs, where the negative shift clamps).
    vim.api.nvim_create_autocmd("FileType", {
      pattern = { "typst", "markdown" },
      callback = function()
        vim.opt_local.textwidth = 0
        vim.opt_local.formatoptions:remove({ "t", "c" })
        vim.opt_local.linebreak = true
        vim.opt_local.breakindent = true
        vim.opt_local.breakindentopt = "list:-1,shift:-2"
        vim.opt_local.showbreak = "↪ "

        -- Blockquotes hang under the quoted text too.
        if vim.bo.filetype == "markdown" then
          vim.opt_local.formatlistpat:append([[\|^\s*>\s*]])
        end

        -- Pin the signcolumn so markdown rendering signs popping
        -- in/out between insert and normal mode doesn't reflow text.
        vim.opt_local.signcolumn = "yes"

        -- Move by visual lines through soft wraps; counted jumps (5j) still
        -- move by real lines so relativenumber targeting keeps working.
        local opts = { buffer = true, expr = true, silent = true }
        vim.keymap.set({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", opts)
        vim.keymap.set({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", opts)
        vim.keymap.set({ "n", "x" }, "$", "v:count == 0 ? 'g$' : '$'", opts)
        vim.keymap.set({ "n", "x" }, "|", "v:count == 0 ? 'g0' : '|'", opts)
      end,
    })

    -- Centered, distraction-free prose is on-demand via zen-mode (<leader>z),
    -- not auto-forced on every markdown/typst buffer. zen-mode floats the
    -- buffer with a dimmed backdrop instead of inserting real empty split
    -- windows, so there are no focusable "noop" panes to navigate around.
    -- See plugins.zen-mode below for the config.

    -- Configure diagnostics
    vim.diagnostic.config({
      virtual_text = true,
      signs = true,
      underline = true,
      update_in_insert = false,
      severity_sort = true,
      float = {
        focusable = false,
        style = "minimal",
        border = "rounded",
        source = "always",
        header = "",
        prefix = "",
      },
    })

    -- Show diagnostics in a floating window on hover
    vim.api.nvim_create_autocmd("CursorHold", {
      pattern = "*",
      callback = function()
        local opts = {
          focusable = false,
          close_events = { "BufLeave", "CursorMoved", "InsertEnter", "FocusLost" },
          border = 'rounded',
          source = 'always',
          prefix = ' ',
          scope = 'cursor',
        }
        vim.diagnostic.open_float(nil, opts)
      end,
    })

    -- recto agent-link bridge. recto launches this neovim with `--listen` and,
    -- when a companion session runs `recto focus <file>:<lines>`, drives the
    -- editor here via `--remote-expr "v:lua.RectoFocus(...)"`. We jump the
    -- cursor to the span and paint the range with a sticky extmark highlight,
    -- mirroring recto's own focus highlight so the agent can point your eyes at
    -- exactly the lines it's talking about. recto falls back to a plain
    -- edit+center if these helpers aren't loaded, so this is purely the nice path.
    do
      local ns = vim.api.nvim_create_namespace("recto_focus")

      local function clear_all()
        for _, b in ipairs(vim.api.nvim_list_bufs()) do
          if vim.api.nvim_buf_is_loaded(b) then
            vim.api.nvim_buf_clear_namespace(b, ns, 0, -1)
          end
        end
      end

      -- Highlight group for the focused span; links to Visual by default so it
      -- tracks the colorscheme, but a theme can define RectoFocus to override.
      vim.api.nvim_set_hl(0, "RectoFocus", { link = "Visual", default = true })

      _G.RectoFocus = function(path, start_line, end_line)
        -- Don't reload the current buffer (would clobber unsaved edits); only
        -- :edit when we're actually switching files.
        local target = vim.fn.fnamemodify(path, ":p")
        local current = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":p")
        if target ~= current then
          vim.cmd("edit " .. vim.fn.fnameescape(path))
        end

        clear_all()

        -- No line range (vim.NIL over the wire) means whole-file focus: we've
        -- opened the file, nothing to highlight.
        if start_line == nil or start_line == vim.NIL then
          return ""
        end
        if end_line == nil or end_line == vim.NIL then
          end_line = start_line
        end

        local last = vim.api.nvim_buf_line_count(0)
        start_line = math.max(1, math.min(start_line, last))
        end_line = math.max(start_line, math.min(end_line, last))

        vim.api.nvim_win_set_cursor(0, { start_line, 0 })
        vim.cmd("normal! zz")

        for l = start_line, end_line do
          vim.api.nvim_buf_set_extmark(0, ns, l - 1, 0, {
            line_hl_group = "RectoFocus",
            hl_eol = true,
          })
        end
        return ""
      end

      _G.RectoClear = function()
        clear_all()
        return ""
      end
    end
  '';

  keymaps = [
    # Aerial
    {
      key = "<leader>a";
      action = "<cmd>AerialToggle<CR>";
      options.desc = "Toggle aerial symbols outline";
    }

    # Distraction-free / centered prose
    {
      key = "<leader>z";
      action = "<cmd>ZenMode<CR>";
      options.desc = "Toggle Zen mode";
    }

    # LazyVim-style quick access
    {
      key = "<leader><space>";
      action.__raw = ''
        function() Snacks.picker.files({ hidden = true, ignored = true }) end
      '';
      options.desc = "Find all files (including gitignored)";
    }
    {
      key = "<leader>/";
      action.__raw = ''
        function() Snacks.picker.grep() end
      '';
      options.desc = "Grep";
    }

    # Backup keybindings
    {
      key = "<leader>o";
      action.__raw = ''
        function() Snacks.picker.files() end
      '';
      options.desc = "Find files (alias)";
    }

    # Snacks picker
    {
      key = "<leader>f";
      action = "";
      options.desc = "+find";
    }
    {
      key = "<leader>ff";
      action.__raw = ''
        function() Snacks.picker.files() end
      '';
      options.desc = "Find files (respecting gitignore)";
    }
    {
      key = "<leader>fF";
      action.__raw = ''
        function() Snacks.picker.files({ hidden = true, ignored = true }) end
      '';
      options.desc = "Find all files (including gitignored)";
    }
    {
      key = "<leader>fg";
      action.__raw = ''
        function() Snacks.picker.grep() end
      '';
      options.desc = "Find words (live grep)";
    }
    {
      key = "<leader>fb";
      action.__raw = ''
        function() Snacks.picker.buffers() end
      '';
      options.desc = "Find buffers";
    }
    {
      key = "<leader>fo";
      action.__raw = ''
        function() Snacks.picker.recent() end
      '';
      options.desc = "Find recent files";
    }
    {
      key = "<leader>f<CR>";
      action.__raw = ''
        function() Snacks.picker.resume() end
      '';
      options.desc = "Resume last search";
    }
    {
      key = "<leader>fs";
      action.__raw = ''
        function() Snacks.picker.lsp_symbols() end
      '';
      options.desc = "Find LSP symbols";
    }

    # Quickfix fuzzy picker
    {
      key = "<leader>q";
      action.__raw = ''
        function() Snacks.picker.qflist() end
      '';
      options.desc = "Fuzzy pick quickfix list";
    }

    # Oil
    {
      key = "-";
      action = "<cmd>Oil<CR>";
      options.desc = "Open parent directory";
    }

    # treesitter-context
    {
      key = "[C";
      action = "<cmd>lua require(\"treesitter-context\").go_to_context(vim.v.count1)<CR>";
      options.desc = "Jump to beginning of context";
    }

    # gitportal
    {
      key = "<leader>g";
      action = "";
      options.desc = "+git";
    }
    {
      key = "<leader>gg";
      action.__raw = ''
        function() Snacks.picker.grep() end
      '';
      options.desc = "Live grep (escape hatch)";
    }
    {
      key = "<leader>gy";
      action.__raw = ''
        function() require("gitportal").copy_link_to_clipboard() end
      '';
      options.desc = "Copy git link to clipboard";
    }
    {
      key = "<leader>gy";
      mode = "v";
      action.__raw = ''
        function() require("gitportal").copy_link_to_clipboard() end
      '';
      options.desc = "Copy git link for selection";
    }
    {
      key = "<leader>go";
      action.__raw = ''
        function() require("gitportal").open_file_in_browser() end
      '';
      options.desc = "Open git link in browser";
    }
    {
      key = "<leader>go";
      mode = "v";
      action.__raw = ''
        function() require("gitportal").open_file_in_browser() end
      '';
      options.desc = "Open git link for selection in browser";
    }

    {
      key = "<leader>gc";
      action = "<cmd>ClaudeChanges<CR>";
      options.desc = "Changed hunks to quickfix (vs index)";
    }
    {
      key = "<leader>gC";
      action = "<cmd>ClaudeChanges origin/main<CR>";
      options.desc = "Changed hunks to quickfix (vs origin/main)";
    }

    # conform-nvim
    {
      key = "<leader>F";
      action = "<cmd>lua require(\"conform\").format({ bufnr = args.buf, async = true })<CR>";
      options.desc = "Format buffer";
    }

    # precognition
    {
      key = "<leader>P";
      action = "<cmd>lua require('precognition').peek()<CR>";
      options.desc = "Peek precognition hints";
    }

    # neo-tree
    {
      key = "<leader>nt";
      action = "<cmd>Neotree toggle<CR>";
      options.desc = "Toggle neo-tree";
    }
  ];

  autoCmd = [
    # Automatic file reloading when files change outside of neovim
    # This is useful when Claude Code modifies files in a separate tmux pane
    # NOTE: For tmux users, add `set -g focus-events on` to ~/.tmux.conf
    {
      event = [
        "FocusGained"
        "BufEnter"
        "CursorHold"
        "CursorHoldI"
      ];
      pattern = "*";
      callback.__raw = ''
        function()
          -- Only check for changes if not in command-line mode
          if vim.fn.mode() ~= 'c' and vim.fn.getcmdwintype() == "" then
            vim.cmd('checktime')
          end
        end
      '';
    }

    # Show a warning when a file is reloaded
    {
      event = [ "FileChangedShellPost" ];
      pattern = "*";
      callback.__raw = ''
        function()
          vim.api.nvim_echo({
            {"File changed on disk. Buffer reloaded.", "WarningMsg"}
          }, false, {})
        end
      '';
    }

    # Re-render markview after a reload from disk. Markview only redraws on
    # TextChanged, which fires for the current buffer alone; its own
    # FileChangedShellPost handler resets queries but doesn't render. So a
    # Markdown buffer reloaded while visible in a non-current window (a split,
    # or behind a picker float) keeps the old overlay on the new text:
    # concealed heading markers eat the starts of words, icons land on the
    # wrong lines. Scheduled so it runs after markview's handler restarts
    # tree-sitter on the buffer.
    {
      event = [ "FileChangedShellPost" ];
      pattern = "*";
      callback.__raw = ''
        function(args)
          local buf = args.buf
          -- Everything goes through pcall so a markview upgrade that moves
          -- these internals degrades to a stale overlay, not an error on
          -- every reload.
          vim.schedule(function()
            if not vim.api.nvim_buf_is_valid(buf) then
              return
            end
            pcall(function()
              local state = require("markview.state")
              if not state.enabled() or not state.buf_attached(buf) then
                return
              end
              local buf_state = state.get_buffer_state(buf, false)
              if not buf_state or not buf_state.enable then
                return
              end
              local markview = require("markview")
              if require("markview.actions").in_preview_mode() then
                markview.render(buf)
              else
                markview.clear(buf)
              end
            end)
          end)
        end
      '';
    }
  ];
}
