# : Manager [[[

[mgr]
cwd = { fg = "@FG@" }

# Find
find_keyword = { fg = "@ERR@", bold = true, italic = true, underline = true }
find_position = { fg = "@ERR@", bold = true, italic = true }

# Marker
marker_copied = { fg = "@SEL@", bg = "@SEL@" }
marker_cut = { fg = "@SEL@", bg = "@SEL@" }
marker_marked = { fg = "@ERR@", bg = "@ERR@" }
marker_selected = { fg = "@FG@", bg = "@FG@" }

# Count
count_copied = { fg = "@FG@", bg = "@SEL@" }
count_cut = { fg = "@FG@", bg = "@SEL@" }
count_selected = { fg = "@BG@", bg = "@FG@" }

# Border
border_style  = { fg = "@ACC@" }

# : ]]]


# : Status [[[

[status]
overall = { fg = "@ACC@" }
sep_left  = { open = "", close = "" }
sep_right = { open = "", close = "" }

# Progress
progress_label = { bold = true }
progress_normal = { fg = "@ACC@", bg = "@BG@" }
progress_error = { fg = "@ERR@", bg = "@BG@" }

# Permissions
perm_type = { fg = "@FG@" }
perm_write = { fg = "@FG@" }
perm_exec = { fg = "@ERR@" }
perm_read = { fg = "@SEL@" }
perm_sep = { fg = "@SEL@" }

# : ]]]


# : Mode [[[

[mode]

normal_main = { bg = "@ACC@", fg = "@BG@", bold = true }
normal_alt  = { bg = "@SEL@", fg = "@FG@" }

select_main = { bg = "@FG@", fg = "@BG@", bold = true }
select_alt  = { bg = "@SEL@", fg = "@FG@" }

unset_main = { bg = "@FG@", fg = "@BG@", bold = true }
unset_alt  = { bg = "@SEL@", fg = "@FG@" }

# : ]]]


# : Input [[[

[input]
border = { fg = "@ACC@" }
title = {}
value = { fg = "@FG@" }
selected = { reversed = true }

# : ]]]


# : Tabs [[[

[tabs]
active = { fg = "@BG@", bold = true, bg = "@ACC@" }
inactive = { fg = "@FG@", bg = "@BG@" }
sep_inner = { open = "", close = "" }

# : ]]]


# : Completion [[[

[cmp]
border = { fg = "@ACC@", bg = "@BG@" }

# : ]]]


# : Tasks [[[

[tasks]
border = { fg = "@ACC@" }
title = {}
hovered = { fg = "@SEL@", underline = true }

# : ]]]


# : Which [[[

[which]
cols = 3
mask = { bg = "@BG@" }
cand = { fg = "@ACC@" }
rest = { fg = "@BG@" }
desc = { fg = "@FG@" }
separator = " ▶ "
separator_style = { fg = "@FG@" }

# : ]]]

# : Spotter [[[

[spot]
border   = { fg = "@ACC@" }
title    = { fg = "@ACC@" }
tbl_col  = { fg = "@FG@" }
tbl_cell = { fg = "@FG@", bg = "@BG@" }

# : ]]]


# : Help [[[

[help]
on = { fg = "@FG@" }
run = { fg = "@FG@" }
hovered = { reversed = true, bold = true }
footer = { fg = "@BG@", bg = "@FG@" }

# : ]]]


# : Notify [[[

[notify]
title_info = { fg = "@FG@" }
title_warn = { fg = "@ACC@" }
title_error = { fg = "@ERR@" }

# : ]]]


# : File-specific styles [[[

[filetype]

rules = [
    # Images
    { mime = "image/*", fg = "@ACC@" },

    # Media
    { mime = "{audio,video}/*", fg = "@FG@" },

    # Archives
    { mime = "application/{zip,rar,7z*,tar,gzip,xz,zstd,bzip*,lzma,compress,archive,cpio,arj,xar,ms-cab*}", fg = "@FG@" },

    # Documents
    { mime = "application/{pdf,doc,rtf}", fg = "@FG@" },

    # Special files
    { mime = "*", is = "orphan", fg = "@BG@", bg = "@ERR@" },
    { mime = "application/*exec*", fg = "@ERR@" },

    # Fallback
    { url = "*", fg = "@FG@" },
    { url = "*/", fg = "@ACC@" },
]

# : ]]]

# : Icons {{{

[icon]
globs = []
dirs  = [
	{ name = ".config", text = "", fg = "@ACC@" },
	{ name = ".git", text = "", fg = "@ACC@" },
	{ name = ".github", text = "", fg = "@ACC@" },
	{ name = ".npm", text = "", fg = "@ACC@" },
	{ name = "Desktop", text = "", fg = "@ACC@" },
	{ name = "Development", text = "", fg = "@ACC@" },
	{ name = "Documents", text = "", fg = "@ACC@" },
	{ name = "Downloads", text = "", fg = "@ACC@" },
	{ name = "Library", text = "", fg = "@ACC@" },
	{ name = "Movies", text = "", fg = "@ACC@" },
	{ name = "Music", text = "", fg = "@ACC@" },
	{ name = "Pictures", text = "", fg = "@ACC@" },
	{ name = "Public", text = "", fg = "@ACC@" },
	{ name = "Videos", text = "", fg = "@ACC@" },
]
files = [
	{ name = ".babelrc", text = "", fg = "@ACC@" },
	{ name = ".bash_profile", text = "", fg = "@ACC@" },
	{ name = ".bashrc", text = "", fg = "@ACC@" },
	{ name = ".clang-format", text = "", fg = "@ACC@" },
	{ name = ".clang-tidy", text = "", fg = "@ACC@" },
	{ name = ".codespellrc", text = "󰓆", fg = "@ACC@" },
	{ name = ".condarc", text = "", fg = "@ACC@" },
	{ name = ".dockerignore", text = "󰡨", fg = "@ACC@" },
	{ name = ".ds_store", text = "", fg = "@ACC@" },
	{ name = ".editorconfig", text = "", fg = "@ACC@" },
	{ name = ".env", text = "", fg = "@ACC@" },
	{ name = ".eslintignore", text = "", fg = "@ACC@" },
	{ name = ".eslintrc", text = "", fg = "@ACC@" },
	{ name = ".git-blame-ignore-revs", text = "", fg = "@ACC@" },
	{ name = ".gitattributes", text = "", fg = "@ACC@" },
	{ name = ".gitconfig", text = "", fg = "@ACC@" },
	{ name = ".gitignore", text = "", fg = "@ACC@" },
	{ name = ".gitlab-ci.yml", text = "", fg = "@ACC@" },
	{ name = ".gitmodules", text = "", fg = "@ACC@" },
	{ name = ".gtkrc-2.0", text = "", fg = "@ACC@" },
	{ name = ".gvimrc", text = "", fg = "@ACC@" },
	{ name = ".justfile", text = "", fg = "@ACC@" },
	{ name = ".luacheckrc", text = "", fg = "@ACC@" },
	{ name = ".luaurc", text = "", fg = "@ACC@" },
	{ name = ".mailmap", text = "󰊢", fg = "@ACC@" },
	{ name = ".nanorc", text = "", fg = "@ACC@" },
	{ name = ".npmignore", text = "", fg = "@ACC@" },
	{ name = ".npmrc", text = "", fg = "@ACC@" },
	{ name = ".nuxtrc", text = "󱄆", fg = "@ACC@" },
	{ name = ".nvmrc", text = "", fg = "@ACC@" },
	{ name = ".pnpmfile.cjs", text = "", fg = "@ACC@" },
	{ name = ".pre-commit-config.yaml", text = "󰛢", fg = "@ACC@" },
	{ name = ".prettierignore", text = "", fg = "@ACC@" },
	{ name = ".prettierrc", text = "", fg = "@ACC@" },
	{ name = ".prettierrc.cjs", text = "", fg = "@ACC@" },
	{ name = ".prettierrc.js", text = "", fg = "@ACC@" },
	{ name = ".prettierrc.json", text = "", fg = "@ACC@" },
	{ name = ".prettierrc.json5", text = "", fg = "@ACC@" },
	{ name = ".prettierrc.mjs", text = "", fg = "@ACC@" },
	{ name = ".prettierrc.toml", text = "", fg = "@ACC@" },
	{ name = ".prettierrc.yaml", text = "", fg = "@ACC@" },
	{ name = ".prettierrc.yml", text = "", fg = "@ACC@" },
	{ name = ".pylintrc", text = "", fg = "@ACC@" },
	{ name = ".settings.json", text = "", fg = "@ACC@" },
	{ name = ".SRCINFO", text = "󰣇", fg = "@ACC@" },
	{ name = ".vimrc", text = "", fg = "@ACC@" },
	{ name = ".Xauthority", text = "", fg = "@ACC@" },
	{ name = ".xinitrc", text = "", fg = "@ACC@" },
	{ name = ".Xresources", text = "", fg = "@ACC@" },
	{ name = ".xsession", text = "", fg = "@ACC@" },
	{ name = ".zprofile", text = "", fg = "@ACC@" },
	{ name = ".zshenv", text = "", fg = "@ACC@" },
	{ name = ".zshrc", text = "", fg = "@ACC@" },
	{ name = "_gvimrc", text = "", fg = "@ACC@" },
	{ name = "_vimrc", text = "", fg = "@ACC@" },
	{ name = "AUTHORS", text = "", fg = "@ACC@" },
	{ name = "AUTHORS.txt", text = "", fg = "@ACC@" },
	{ name = "brewfile", text = "", fg = "@ACC@" },
	{ name = "bspwmrc", text = "", fg = "@ACC@" },
	{ name = "build", text = "", fg = "@ACC@" },
	{ name = "build.gradle", text = "", fg = "@ACC@" },
	{ name = "build.zig.zon", text = "", fg = "@ACC@" },
	{ name = "bun.lock", text = "", fg = "@ACC@" },
	{ name = "bun.lockb", text = "", fg = "@ACC@" },
	{ name = "cantorrc", text = "", fg = "@ACC@" },
	{ name = "checkhealth", text = "󰓙", fg = "@ACC@" },
	{ name = "cmakelists.txt", text = "", fg = "@ACC@" },
	{ name = "code_of_conduct", text = "", fg = "@ACC@" },
	{ name = "code_of_conduct.md", text = "", fg = "@ACC@" },
	{ name = "commit_editmsg", text = "", fg = "@ACC@" },
	{ name = "commitlint.config.js", text = "󰜘", fg = "@ACC@" },
	{ name = "commitlint.config.ts", text = "󰜘", fg = "@ACC@" },
	{ name = "compose.yaml", text = "󰡨", fg = "@ACC@" },
	{ name = "compose.yml", text = "󰡨", fg = "@ACC@" },
	{ name = "config", text = "", fg = "@ACC@" },
	{ name = "containerfile", text = "󰡨", fg = "@ACC@" },
	{ name = "copying", text = "", fg = "@ACC@" },
	{ name = "copying.lesser", text = "", fg = "@ACC@" },
	{ name = "Directory.Build.props", text = "", fg = "@ACC@" },
	{ name = "Directory.Build.targets", text = "", fg = "@ACC@" },
	{ name = "Directory.Packages.props", text = "", fg = "@ACC@" },
	{ name = "docker-compose.yaml", text = "󰡨", fg = "@ACC@" },
	{ name = "docker-compose.yml", text = "󰡨", fg = "@ACC@" },
	{ name = "dockerfile", text = "󰡨", fg = "@ACC@" },
	{ name = "eslint.config.cjs", text = "", fg = "@ACC@" },
	{ name = "eslint.config.js", text = "", fg = "@ACC@" },
	{ name = "eslint.config.mjs", text = "", fg = "@ACC@" },
	{ name = "eslint.config.ts", text = "", fg = "@ACC@" },
	{ name = "ext_typoscript_setup.txt", text = "", fg = "@ACC@" },
	{ name = "favicon.ico", text = "", fg = "@ACC@" },
	{ name = "fp-info-cache", text = "", fg = "@ACC@" },
	{ name = "fp-lib-table", text = "", fg = "@ACC@" },
	{ name = "FreeCAD.conf", text = "", fg = "@ACC@" },
	{ name = "Gemfile", text = "", fg = "@ACC@" },
	{ name = "gnumakefile", text = "", fg = "@ACC@" },
	{ name = "go.mod", text = "", fg = "@ACC@" },
	{ name = "go.sum", text = "", fg = "@ACC@" },
	{ name = "go.work", text = "", fg = "@ACC@" },
	{ name = "gradle-wrapper.properties", text = "", fg = "@ACC@" },
	{ name = "gradle.properties", text = "", fg = "@ACC@" },
	{ name = "gradlew", text = "", fg = "@ACC@" },
	{ name = "groovy", text = "", fg = "@ACC@" },
	{ name = "gruntfile.babel.js", text = "", fg = "@ACC@" },
	{ name = "gruntfile.coffee", text = "", fg = "@ACC@" },
	{ name = "gruntfile.js", text = "", fg = "@ACC@" },
	{ name = "gruntfile.ts", text = "", fg = "@ACC@" },
	{ name = "gtkrc", text = "", fg = "@ACC@" },
	{ name = "gulpfile.babel.js", text = "", fg = "@ACC@" },
	{ name = "gulpfile.coffee", text = "", fg = "@ACC@" },
	{ name = "gulpfile.js", text = "", fg = "@ACC@" },
	{ name = "gulpfile.ts", text = "", fg = "@ACC@" },
	{ name = "hypridle.conf", text = "", fg = "@ACC@" },
	{ name = "hyprland.conf", text = "", fg = "@ACC@" },
	{ name = "hyprlandd.conf", text = "", fg = "@ACC@" },
	{ name = "hyprlock.conf", text = "", fg = "@ACC@" },
	{ name = "hyprpaper.conf", text = "", fg = "@ACC@" },
	{ name = "hyprsunset.conf", text = "", fg = "@ACC@" },
	{ name = "i18n.config.js", text = "󰗊", fg = "@ACC@" },
	{ name = "i18n.config.ts", text = "󰗊", fg = "@ACC@" },
	{ name = "i3blocks.conf", text = "", fg = "@ACC@" },
	{ name = "i3status.conf", text = "", fg = "@ACC@" },
	{ name = "index.theme", text = "", fg = "@ACC@" },
	{ name = "ionic.config.json", text = "", fg = "@ACC@" },
	{ name = "Jenkinsfile", text = "", fg = "@ACC@" },
	{ name = "justfile", text = "", fg = "@ACC@" },
	{ name = "kalgebrarc", text = "", fg = "@ACC@" },
	{ name = "kdeglobals", text = "", fg = "@ACC@" },
	{ name = "kdenlive-layoutsrc", text = "", fg = "@ACC@" },
	{ name = "kdenliverc", text = "", fg = "@ACC@" },
	{ name = "kritadisplayrc", text = "", fg = "@ACC@" },
	{ name = "kritarc", text = "", fg = "@ACC@" },
	{ name = "license", text = "", fg = "@ACC@" },
	{ name = "license.md", text = "", fg = "@ACC@" },
	{ name = "lxde-rc.xml", text = "", fg = "@ACC@" },
	{ name = "lxqt.conf", text = "", fg = "@ACC@" },
	{ name = "makefile", text = "", fg = "@ACC@" },
	{ name = "mix.lock", text = "", fg = "@ACC@" },
	{ name = "mpv.conf", text = "", fg = "@ACC@" },
	{ name = "next.config.cjs", text = "", fg = "@ACC@" },
	{ name = "next.config.js", text = "", fg = "@ACC@" },
	{ name = "next.config.ts", text = "", fg = "@ACC@" },
	{ name = "node_modules", text = "", fg = "@ACC@" },
	{ name = "nuxt.config.cjs", text = "󱄆", fg = "@ACC@" },
	{ name = "nuxt.config.js", text = "󱄆", fg = "@ACC@" },
	{ name = "nuxt.config.mjs", text = "󱄆", fg = "@ACC@" },
	{ name = "nuxt.config.ts", text = "󱄆", fg = "@ACC@" },
	{ name = "package-lock.json", text = "", fg = "@ACC@" },
	{ name = "package.json", text = "", fg = "@ACC@" },
	{ name = "PKGBUILD", text = "", fg = "@ACC@" },
	{ name = "platformio.ini", text = "", fg = "@ACC@" },
	{ name = "playwright.config.cjs", text = "", fg = "@ACC@" },
	{ name = "playwright.config.cts", text = "", fg = "@ACC@" },
	{ name = "playwright.config.js", text = "", fg = "@ACC@" },
	{ name = "playwright.config.mjs", text = "", fg = "@ACC@" },
	{ name = "playwright.config.mts", text = "", fg = "@ACC@" },
	{ name = "playwright.config.ts", text = "", fg = "@ACC@" },
	{ name = "pnpm-lock.yaml", text = "", fg = "@ACC@" },
	{ name = "pnpm-workspace.yaml", text = "", fg = "@ACC@" },
	{ name = "pom.xml", text = "", fg = "@ACC@" },
	{ name = "prettier.config.cjs", text = "", fg = "@ACC@" },
	{ name = "prettier.config.js", text = "", fg = "@ACC@" },
	{ name = "prettier.config.mjs", text = "", fg = "@ACC@" },
	{ name = "prettier.config.ts", text = "", fg = "@ACC@" },
	{ name = "prisma.config.mts", text = "", fg = "@ACC@" },
	{ name = "prisma.config.ts", text = "", fg = "@ACC@" },
	{ name = "procfile", text = "", fg = "@ACC@" },
	{ name = "PrusaSlicer.ini", text = "", fg = "@ACC@" },
	{ name = "PrusaSlicerGcodeViewer.ini", text = "", fg = "@ACC@" },
	{ name = "py.typed", text = "", fg = "@ACC@" },
	{ name = "QtProject.conf", text = "", fg = "@ACC@" },
	{ name = "rakefile", text = "", fg = "@ACC@" },
	{ name = "readme", text = "󰂺", fg = "@ACC@" },
	{ name = "readme.md", text = "󰂺", fg = "@ACC@" },
	{ name = "rmd", text = "", fg = "@ACC@" },
	{ name = "robots.txt", text = "󰚩", fg = "@ACC@" },
	{ name = "security", text = "󰒃", fg = "@ACC@" },
	{ name = "security.md", text = "󰒃", fg = "@ACC@" },
	{ name = "settings.gradle", text = "", fg = "@ACC@" },
	{ name = "svelte.config.js", text = "", fg = "@ACC@" },
	{ name = "sxhkdrc", text = "", fg = "@ACC@" },
	{ name = "sym-lib-table", text = "", fg = "@ACC@" },
	{ name = "tailwind.config.js", text = "󱏿", fg = "@ACC@" },
	{ name = "tailwind.config.mjs", text = "󱏿", fg = "@ACC@" },
	{ name = "tailwind.config.ts", text = "󱏿", fg = "@ACC@" },
	{ name = "tmux.conf", text = "", fg = "@ACC@" },
	{ name = "tmux.conf.local", text = "", fg = "@ACC@" },
	{ name = "tsconfig.json", text = "", fg = "@ACC@" },
	{ name = "unlicense", text = "", fg = "@ACC@" },
	{ name = "vagrantfile", text = "", fg = "@ACC@" },
	{ name = "vercel.json", text = "", fg = "@ACC@" },
	{ name = "vite.config.cjs", text = "", fg = "@ACC@" },
	{ name = "vite.config.cts", text = "", fg = "@ACC@" },
	{ name = "vite.config.js", text = "", fg = "@ACC@" },
	{ name = "vite.config.mjs", text = "", fg = "@ACC@" },
	{ name = "vite.config.mts", text = "", fg = "@ACC@" },
	{ name = "vite.config.ts", text = "", fg = "@ACC@" },
	{ name = "vitest.config.cjs", text = "", fg = "@ACC@" },
	{ name = "vitest.config.cts", text = "", fg = "@ACC@" },
	{ name = "vitest.config.js", text = "", fg = "@ACC@" },
	{ name = "vitest.config.mjs", text = "", fg = "@ACC@" },
	{ name = "vitest.config.mts", text = "", fg = "@ACC@" },
	{ name = "vitest.config.ts", text = "", fg = "@ACC@" },
	{ name = "vlcrc", text = "󰕼", fg = "@ACC@" },
	{ name = "webpack", text = "󰜫", fg = "@ACC@" },
	{ name = "weston.ini", text = "", fg = "@ACC@" },
	{ name = "workspace", text = "", fg = "@ACC@" },
	{ name = "wrangler.jsonc", text = "", fg = "@ACC@" },
	{ name = "wrangler.toml", text = "", fg = "@ACC@" },
	{ name = "xdph.conf", text = "", fg = "@ACC@" },
	{ name = "xmobarrc", text = "", fg = "@ACC@" },
	{ name = "xmobarrc.hs", text = "", fg = "@ACC@" },
	{ name = "xmonad.hs", text = "", fg = "@ACC@" },
	{ name = "xorg.conf", text = "", fg = "@ACC@" },
	{ name = "xsettingsd.conf", text = "", fg = "@ACC@" },
]
exts = [
	{ name = "3gp", text = "", fg = "@ACC@" },
	{ name = "3mf", text = "󰆧", fg = "@ACC@" },
	{ name = "7z", text = "", fg = "@ACC@" },
	{ name = "a", text = "", fg = "@ACC@" },
	{ name = "aac", text = "", fg = "@ACC@" },
	{ name = "ada", text = "", fg = "@ACC@" },
	{ name = "adb", text = "", fg = "@ACC@" },
	{ name = "ads", text = "", fg = "@ACC@" },
	{ name = "ai", text = "", fg = "@ACC@" },
	{ name = "aif", text = "", fg = "@ACC@" },
	{ name = "aiff", text = "", fg = "@ACC@" },
	{ name = "android", text = "", fg = "@ACC@" },
	{ name = "ape", text = "", fg = "@ACC@" },
	{ name = "apk", text = "", fg = "@ACC@" },
	{ name = "apl", text = "", fg = "@ACC@" },
	{ name = "app", text = "", fg = "@ACC@" },
	{ name = "applescript", text = "", fg = "@ACC@" },
	{ name = "asc", text = "󰦝", fg = "@ACC@" },
	{ name = "asm", text = "", fg = "@ACC@" },
	{ name = "ass", text = "󰨖", fg = "@ACC@" },
	{ name = "astro", text = "", fg = "@ACC@" },
	{ name = "avif", text = "", fg = "@ACC@" },
	{ name = "awk", text = "", fg = "@ACC@" },
	{ name = "azcli", text = "", fg = "@ACC@" },
	{ name = "bak", text = "󰁯", fg = "@ACC@" },
	{ name = "bash", text = "", fg = "@ACC@" },
	{ name = "bat", text = "", fg = "@ACC@" },
	{ name = "bazel", text = "", fg = "@ACC@" },
	{ name = "bib", text = "󱉟", fg = "@ACC@" },
	{ name = "bicep", text = "", fg = "@ACC@" },
	{ name = "bicepparam", text = "", fg = "@ACC@" },
	{ name = "bin", text = "", fg = "@ACC@" },
	{ name = "blade.php", text = "", fg = "@ACC@" },
	{ name = "blend", text = "󰂫", fg = "@ACC@" },
	{ name = "blp", text = "󰺾", fg = "@ACC@" },
	{ name = "bmp", text = "", fg = "@ACC@" },
	{ name = "bqn", text = "", fg = "@ACC@" },
	{ name = "brep", text = "󰻫", fg = "@ACC@" },
	{ name = "bz", text = "", fg = "@ACC@" },
	{ name = "bz2", text = "", fg = "@ACC@" },
	{ name = "bz3", text = "", fg = "@ACC@" },
	{ name = "bzl", text = "", fg = "@ACC@" },
	{ name = "c", text = "", fg = "@ACC@" },
	{ name = "c++", text = "", fg = "@ACC@" },
	{ name = "cache", text = "", fg = "@ACC@" },
	{ name = "cast", text = "", fg = "@ACC@" },
	{ name = "cbl", text = "", fg = "@ACC@" },
	{ name = "cc", text = "", fg = "@ACC@" },
	{ name = "ccm", text = "", fg = "@ACC@" },
	{ name = "cfc", text = "", fg = "@ACC@" },
	{ name = "cfg", text = "", fg = "@ACC@" },
	{ name = "cfm", text = "", fg = "@ACC@" },
	{ name = "cjs", text = "", fg = "@ACC@" },
	{ name = "clj", text = "", fg = "@ACC@" },
	{ name = "cljc", text = "", fg = "@ACC@" },
	{ name = "cljd", text = "", fg = "@ACC@" },
	{ name = "cljs", text = "", fg = "@ACC@" },
	{ name = "cmake", text = "", fg = "@ACC@" },
	{ name = "cob", text = "", fg = "@ACC@" },
	{ name = "cobol", text = "", fg = "@ACC@" },
	{ name = "coffee", text = "", fg = "@ACC@" },
	{ name = "conda", text = "", fg = "@ACC@" },
	{ name = "conf", text = "", fg = "@ACC@" },
	{ name = "config.ru", text = "", fg = "@ACC@" },
	{ name = "cow", text = "󰆚", fg = "@ACC@" },
	{ name = "cp", text = "", fg = "@ACC@" },
	{ name = "cpp", text = "", fg = "@ACC@" },
	{ name = "cppm", text = "", fg = "@ACC@" },
	{ name = "cpy", text = "", fg = "@ACC@" },
	{ name = "cr", text = "", fg = "@ACC@" },
	{ name = "crdownload", text = "", fg = "@ACC@" },
	{ name = "cs", text = "󰌛", fg = "@ACC@" },
	{ name = "csh", text = "", fg = "@ACC@" },
	{ name = "cshtml", text = "󱦗", fg = "@ACC@" },
	{ name = "cson", text = "", fg = "@ACC@" },
	{ name = "csproj", text = "󰪮", fg = "@ACC@" },
	{ name = "css", text = "", fg = "@ACC@" },
	{ name = "csv", text = "", fg = "@ACC@" },
	{ name = "cts", text = "", fg = "@ACC@" },
	{ name = "cu", text = "", fg = "@ACC@" },
	{ name = "cue", text = "󰲹", fg = "@ACC@" },
	{ name = "cuh", text = "", fg = "@ACC@" },
	{ name = "cxx", text = "", fg = "@ACC@" },
	{ name = "cxxm", text = "", fg = "@ACC@" },
	{ name = "d", text = "", fg = "@ACC@" },
	{ name = "d.ts", text = "", fg = "@ACC@" },
	{ name = "dart", text = "", fg = "@ACC@" },
	{ name = "db", text = "", fg = "@ACC@" },
	{ name = "dconf", text = "", fg = "@ACC@" },
	{ name = "desktop", text = "", fg = "@ACC@" },
	{ name = "diff", text = "", fg = "@ACC@" },
	{ name = "dll", text = "", fg = "@ACC@" },
	{ name = "doc", text = "󰈬", fg = "@ACC@" },
	{ name = "Dockerfile", text = "󰡨", fg = "@ACC@" },
	{ name = "dockerignore", text = "󰡨", fg = "@ACC@" },
	{ name = "docx", text = "󰈬", fg = "@ACC@" },
	{ name = "dot", text = "󱁉", fg = "@ACC@" },
	{ name = "download", text = "", fg = "@ACC@" },
	{ name = "drl", text = "", fg = "@ACC@" },
	{ name = "dropbox", text = "", fg = "@ACC@" },
	{ name = "dump", text = "", fg = "@ACC@" },
	{ name = "dwg", text = "󰻫", fg = "@ACC@" },
	{ name = "dxf", text = "󰻫", fg = "@ACC@" },
	{ name = "ebook", text = "", fg = "@ACC@" },
	{ name = "ebuild", text = "", fg = "@ACC@" },
	{ name = "edn", text = "", fg = "@ACC@" },
	{ name = "eex", text = "", fg = "@ACC@" },
	{ name = "ejs", text = "", fg = "@ACC@" },
	{ name = "el", text = "", fg = "@ACC@" },
	{ name = "elc", text = "", fg = "@ACC@" },
	{ name = "elf", text = "", fg = "@ACC@" },
	{ name = "elm", text = "", fg = "@ACC@" },
	{ name = "eln", text = "", fg = "@ACC@" },
	{ name = "env", text = "", fg = "@ACC@" },
	{ name = "eot", text = "", fg = "@ACC@" },
	{ name = "epp", text = "", fg = "@ACC@" },
	{ name = "epub", text = "", fg = "@ACC@" },
	{ name = "erb", text = "", fg = "@ACC@" },
	{ name = "erl", text = "", fg = "@ACC@" },
	{ name = "ex", text = "", fg = "@ACC@" },
	{ name = "exe", text = "", fg = "@ACC@" },
	{ name = "exs", text = "", fg = "@ACC@" },
	{ name = "f#", text = "", fg = "@ACC@" },
	{ name = "f3d", text = "󰻫", fg = "@ACC@" },
	{ name = "f90", text = "󱈚", fg = "@ACC@" },
	{ name = "fbx", text = "󰆧", fg = "@ACC@" },
	{ name = "fcbak", text = "", fg = "@ACC@" },
	{ name = "fcmacro", text = "", fg = "@ACC@" },
	{ name = "fcmat", text = "", fg = "@ACC@" },
	{ name = "fcparam", text = "", fg = "@ACC@" },
	{ name = "fcscript", text = "", fg = "@ACC@" },
	{ name = "fcstd", text = "", fg = "@ACC@" },
	{ name = "fcstd1", text = "", fg = "@ACC@" },
	{ name = "fctb", text = "", fg = "@ACC@" },
	{ name = "fctl", text = "", fg = "@ACC@" },
	{ name = "fdmdownload", text = "", fg = "@ACC@" },
	{ name = "feature", text = "", fg = "@ACC@" },
	{ name = "fish", text = "", fg = "@ACC@" },
	{ name = "flac", text = "", fg = "@ACC@" },
	{ name = "flc", text = "", fg = "@ACC@" },
	{ name = "flf", text = "", fg = "@ACC@" },
	{ name = "fnl", text = "", fg = "@ACC@" },
	{ name = "fodg", text = "", fg = "@ACC@" },
	{ name = "fodp", text = "", fg = "@ACC@" },
	{ name = "fods", text = "", fg = "@ACC@" },
	{ name = "fodt", text = "", fg = "@ACC@" },
	{ name = "frag", text = "", fg = "@ACC@" },
	{ name = "fs", text = "", fg = "@ACC@" },
	{ name = "fsi", text = "", fg = "@ACC@" },
	{ name = "fsscript", text = "", fg = "@ACC@" },
	{ name = "fsx", text = "", fg = "@ACC@" },
	{ name = "gcode", text = "󰐫", fg = "@ACC@" },
	{ name = "gd", text = "", fg = "@ACC@" },
	{ name = "gemspec", text = "", fg = "@ACC@" },
	{ name = "geom", text = "", fg = "@ACC@" },
	{ name = "gif", text = "", fg = "@ACC@" },
	{ name = "git", text = "", fg = "@ACC@" },
	{ name = "glb", text = "", fg = "@ACC@" },
	{ name = "gleam", text = "", fg = "@ACC@" },
	{ name = "glsl", text = "", fg = "@ACC@" },
	{ name = "gnumakefile", text = "", fg = "@ACC@" },
	{ name = "go", text = "", fg = "@ACC@" },
	{ name = "godot", text = "", fg = "@ACC@" },
	{ name = "gpr", text = "", fg = "@ACC@" },
	{ name = "gql", text = "", fg = "@ACC@" },
	{ name = "gradle", text = "", fg = "@ACC@" },
	{ name = "graphql", text = "", fg = "@ACC@" },
	{ name = "gresource", text = "", fg = "@ACC@" },
	{ name = "gv", text = "󱁉", fg = "@ACC@" },
	{ name = "gz", text = "", fg = "@ACC@" },
	{ name = "h", text = "", fg = "@ACC@" },
	{ name = "haml", text = "", fg = "@ACC@" },
	{ name = "hbs", text = "", fg = "@ACC@" },
	{ name = "heex", text = "", fg = "@ACC@" },
	{ name = "hex", text = "", fg = "@ACC@" },
	{ name = "hh", text = "", fg = "@ACC@" },
	{ name = "hpp", text = "", fg = "@ACC@" },
	{ name = "hrl", text = "", fg = "@ACC@" },
	{ name = "hs", text = "", fg = "@ACC@" },
	{ name = "htm", text = "", fg = "@ACC@" },
	{ name = "html", text = "", fg = "@ACC@" },
	{ name = "http", text = "", fg = "@ACC@" },
	{ name = "huff", text = "󰡘", fg = "@ACC@" },
	{ name = "hurl", text = "", fg = "@ACC@" },
	{ name = "hx", text = "", fg = "@ACC@" },
	{ name = "hxx", text = "", fg = "@ACC@" },
	{ name = "ical", text = "", fg = "@ACC@" },
	{ name = "icalendar", text = "", fg = "@ACC@" },
	{ name = "ico", text = "", fg = "@ACC@" },
	{ name = "ics", text = "", fg = "@ACC@" },
	{ name = "ifb", text = "", fg = "@ACC@" },
	{ name = "ifc", text = "󰻫", fg = "@ACC@" },
	{ name = "ige", text = "󰻫", fg = "@ACC@" },
	{ name = "iges", text = "󰻫", fg = "@ACC@" },
	{ name = "igs", text = "󰻫", fg = "@ACC@" },
	{ name = "image", text = "", fg = "@ACC@" },
	{ name = "img", text = "", fg = "@ACC@" },
	{ name = "import", text = "", fg = "@ACC@" },
	{ name = "info", text = "", fg = "@ACC@" },
	{ name = "ini", text = "", fg = "@ACC@" },
	{ name = "ino", text = "", fg = "@ACC@" },
	{ name = "ipynb", text = "", fg = "@ACC@" },
	{ name = "iso", text = "", fg = "@ACC@" },
	{ name = "ixx", text = "", fg = "@ACC@" },
	{ name = "jar", text = "", fg = "@ACC@" },
	{ name = "java", text = "", fg = "@ACC@" },
	{ name = "jl", text = "", fg = "@ACC@" },
	{ name = "jpeg", text = "", fg = "@ACC@" },
	{ name = "jpg", text = "", fg = "@ACC@" },
	{ name = "js", text = "", fg = "@ACC@" },
	{ name = "json", text = "", fg = "@ACC@" },
	{ name = "json5", text = "", fg = "@ACC@" },
	{ name = "jsonc", text = "", fg = "@ACC@" },
	{ name = "jsx", text = "", fg = "@ACC@" },
	{ name = "jwmrc", text = "", fg = "@ACC@" },
	{ name = "jxl", text = "", fg = "@ACC@" },
	{ name = "kbx", text = "󰯄", fg = "@ACC@" },
	{ name = "kdb", text = "", fg = "@ACC@" },
	{ name = "kdbx", text = "", fg = "@ACC@" },
	{ name = "kdenlive", text = "", fg = "@ACC@" },
	{ name = "kdenlivetitle", text = "", fg = "@ACC@" },
	{ name = "kicad_dru", text = "", fg = "@ACC@" },
	{ name = "kicad_mod", text = "", fg = "@ACC@" },
	{ name = "kicad_pcb", text = "", fg = "@ACC@" },
	{ name = "kicad_prl", text = "", fg = "@ACC@" },
	{ name = "kicad_pro", text = "", fg = "@ACC@" },
	{ name = "kicad_sch", text = "", fg = "@ACC@" },
	{ name = "kicad_sym", text = "", fg = "@ACC@" },
	{ name = "kicad_wks", text = "", fg = "@ACC@" },
	{ name = "ko", text = "", fg = "@ACC@" },
	{ name = "kpp", text = "", fg = "@ACC@" },
	{ name = "kra", text = "", fg = "@ACC@" },
	{ name = "krz", text = "", fg = "@ACC@" },
	{ name = "ksh", text = "", fg = "@ACC@" },
	{ name = "kt", text = "", fg = "@ACC@" },
	{ name = "kts", text = "", fg = "@ACC@" },
	{ name = "lck", text = "", fg = "@ACC@" },
	{ name = "leex", text = "", fg = "@ACC@" },
	{ name = "less", text = "", fg = "@ACC@" },
	{ name = "lff", text = "", fg = "@ACC@" },
	{ name = "lhs", text = "", fg = "@ACC@" },
	{ name = "lib", text = "", fg = "@ACC@" },
	{ name = "license", text = "", fg = "@ACC@" },
	{ name = "liquid", text = "", fg = "@ACC@" },
	{ name = "lock", text = "", fg = "@ACC@" },
	{ name = "log", text = "󰌱", fg = "@ACC@" },
	{ name = "lrc", text = "󰨖", fg = "@ACC@" },
	{ name = "lua", text = "", fg = "@ACC@" },
	{ name = "luac", text = "", fg = "@ACC@" },
	{ name = "luau", text = "", fg = "@ACC@" },
	{ name = "m", text = "", fg = "@ACC@" },
	{ name = "m3u", text = "󰲹", fg = "@ACC@" },
	{ name = "m3u8", text = "󰲹", fg = "@ACC@" },
	{ name = "m4a", text = "", fg = "@ACC@" },
	{ name = "m4v", text = "", fg = "@ACC@" },
	{ name = "magnet", text = "", fg = "@ACC@" },
	{ name = "makefile", text = "", fg = "@ACC@" },
	{ name = "markdown", text = "", fg = "@ACC@" },
	{ name = "material", text = "", fg = "@ACC@" },
	{ name = "md", text = "", fg = "@ACC@" },
	{ name = "md5", text = "󰕥", fg = "@ACC@" },
	{ name = "mdx", text = "", fg = "@ACC@" },
	{ name = "mint", text = "󰌪", fg = "@ACC@" },
	{ name = "mjs", text = "", fg = "@ACC@" },
	{ name = "mk", text = "", fg = "@ACC@" },
	{ name = "mkv", text = "", fg = "@ACC@" },
	{ name = "ml", text = "", fg = "@ACC@" },
	{ name = "mli", text = "", fg = "@ACC@" },
	{ name = "mm", text = "", fg = "@ACC@" },
	{ name = "mo", text = "", fg = "@ACC@" },
	{ name = "mobi", text = "", fg = "@ACC@" },
	{ name = "mojo", text = "", fg = "@ACC@" },
	{ name = "mov", text = "", fg = "@ACC@" },
	{ name = "mp3", text = "", fg = "@ACC@" },
	{ name = "mp4", text = "", fg = "@ACC@" },
	{ name = "mpp", text = "", fg = "@ACC@" },
	{ name = "msf", text = "", fg = "@ACC@" },
	{ name = "mts", text = "", fg = "@ACC@" },
	{ name = "mustache", text = "", fg = "@ACC@" },
	{ name = "nfo", text = "", fg = "@ACC@" },
	{ name = "nim", text = "", fg = "@ACC@" },
	{ name = "nix", text = "", fg = "@ACC@" },
	{ name = "norg", text = "", fg = "@ACC@" },
	{ name = "nswag", text = "", fg = "@ACC@" },
	{ name = "nu", text = "", fg = "@ACC@" },
	{ name = "o", text = "", fg = "@ACC@" },
	{ name = "obj", text = "󰆧", fg = "@ACC@" },
	{ name = "odf", text = "", fg = "@ACC@" },
	{ name = "odg", text = "", fg = "@ACC@" },
	{ name = "odin", text = "󰟢", fg = "@ACC@" },
	{ name = "odp", text = "", fg = "@ACC@" },
	{ name = "ods", text = "", fg = "@ACC@" },
	{ name = "odt", text = "", fg = "@ACC@" },
	{ name = "oga", text = "", fg = "@ACC@" },
	{ name = "ogg", text = "", fg = "@ACC@" },
	{ name = "ogv", text = "", fg = "@ACC@" },
	{ name = "ogx", text = "", fg = "@ACC@" },
	{ name = "opus", text = "", fg = "@ACC@" },
	{ name = "org", text = "", fg = "@ACC@" },
	{ name = "otf", text = "", fg = "@ACC@" },
	{ name = "out", text = "", fg = "@ACC@" },
	{ name = "part", text = "", fg = "@ACC@" },
	{ name = "patch", text = "", fg = "@ACC@" },
	{ name = "pck", text = "", fg = "@ACC@" },
	{ name = "pcm", text = "", fg = "@ACC@" },
	{ name = "pdf", text = "", fg = "@ACC@" },
	{ name = "php", text = "", fg = "@ACC@" },
	{ name = "pl", text = "", fg = "@ACC@" },
	{ name = "pls", text = "󰲹", fg = "@ACC@" },
	{ name = "ply", text = "󰆧", fg = "@ACC@" },
	{ name = "pm", text = "", fg = "@ACC@" },
	{ name = "png", text = "", fg = "@ACC@" },
	{ name = "po", text = "", fg = "@ACC@" },
	{ name = "pot", text = "", fg = "@ACC@" },
	{ name = "pp", text = "", fg = "@ACC@" },
	{ name = "ppt", text = "󰈧", fg = "@ACC@" },
	{ name = "pptx", text = "󰈧", fg = "@ACC@" },
	{ name = "prisma", text = "", fg = "@ACC@" },
	{ name = "pro", text = "", fg = "@ACC@" },
	{ name = "ps1", text = "󰨊", fg = "@ACC@" },
	{ name = "psb", text = "", fg = "@ACC@" },
	{ name = "psd", text = "", fg = "@ACC@" },
	{ name = "psd1", text = "󰨊", fg = "@ACC@" },
	{ name = "psm1", text = "󰨊", fg = "@ACC@" },
	{ name = "pub", text = "󰷖", fg = "@ACC@" },
	{ name = "pxd", text = "", fg = "@ACC@" },
	{ name = "pxi", text = "", fg = "@ACC@" },
	{ name = "py", text = "", fg = "@ACC@" },
	{ name = "pyc", text = "", fg = "@ACC@" },
	{ name = "pyd", text = "", fg = "@ACC@" },
	{ name = "pyi", text = "", fg = "@ACC@" },
	{ name = "pyo", text = "", fg = "@ACC@" },
	{ name = "pyw", text = "", fg = "@ACC@" },
	{ name = "pyx", text = "", fg = "@ACC@" },
	{ name = "qm", text = "", fg = "@ACC@" },
	{ name = "qml", text = "", fg = "@ACC@" },
	{ name = "qrc", text = "", fg = "@ACC@" },
	{ name = "qss", text = "", fg = "@ACC@" },
	{ name = "query", text = "", fg = "@ACC@" },
	{ name = "R", text = "󰟔", fg = "@ACC@" },
	{ name = "r", text = "󰟔", fg = "@ACC@" },
	{ name = "rake", text = "", fg = "@ACC@" },
	{ name = "rar", text = "", fg = "@ACC@" },
	{ name = "rasi", text = "", fg = "@ACC@" },
	{ name = "razor", text = "󱦘", fg = "@ACC@" },
	{ name = "rb", text = "", fg = "@ACC@" },
	{ name = "res", text = "", fg = "@ACC@" },
	{ name = "resi", text = "", fg = "@ACC@" },
	{ name = "rlib", text = "", fg = "@ACC@" },
	{ name = "rmd", text = "", fg = "@ACC@" },
	{ name = "rproj", text = "󰗆", fg = "@ACC@" },
	{ name = "rs", text = "", fg = "@ACC@" },
	{ name = "rss", text = "", fg = "@ACC@" },
	{ name = "s", text = "", fg = "@ACC@" },
	{ name = "sass", text = "", fg = "@ACC@" },
	{ name = "sbt", text = "", fg = "@ACC@" },
	{ name = "sc", text = "", fg = "@ACC@" },
	{ name = "scad", text = "", fg = "@ACC@" },
	{ name = "scala", text = "", fg = "@ACC@" },
	{ name = "scm", text = "󰘧", fg = "@ACC@" },
	{ name = "scss", text = "", fg = "@ACC@" },
	{ name = "sh", text = "", fg = "@ACC@" },
	{ name = "sha1", text = "󰕥", fg = "@ACC@" },
	{ name = "sha224", text = "󰕥", fg = "@ACC@" },
	{ name = "sha256", text = "󰕥", fg = "@ACC@" },
	{ name = "sha384", text = "󰕥", fg = "@ACC@" },
	{ name = "sha512", text = "󰕥", fg = "@ACC@" },
	{ name = "sig", text = "󰘧", fg = "@ACC@" },
	{ name = "signature", text = "󰘧", fg = "@ACC@" },
	{ name = "skp", text = "󰻫", fg = "@ACC@" },
	{ name = "sldasm", text = "󰻫", fg = "@ACC@" },
	{ name = "sldprt", text = "󰻫", fg = "@ACC@" },
	{ name = "slim", text = "", fg = "@ACC@" },
	{ name = "sln", text = "", fg = "@ACC@" },
	{ name = "slnx", text = "", fg = "@ACC@" },
	{ name = "slvs", text = "󰻫", fg = "@ACC@" },
	{ name = "sml", text = "󰘧", fg = "@ACC@" },
	{ name = "so", text = "", fg = "@ACC@" },
	{ name = "sol", text = "", fg = "@ACC@" },
	{ name = "spec.js", text = "", fg = "@ACC@" },
	{ name = "spec.jsx", text = "", fg = "@ACC@" },
	{ name = "spec.ts", text = "", fg = "@ACC@" },
	{ name = "spec.tsx", text = "", fg = "@ACC@" },
	{ name = "spx", text = "", fg = "@ACC@" },
	{ name = "sql", text = "", fg = "@ACC@" },
	{ name = "sqlite", text = "", fg = "@ACC@" },
	{ name = "sqlite3", text = "", fg = "@ACC@" },
	{ name = "srt", text = "󰨖", fg = "@ACC@" },
	{ name = "ssa", text = "󰨖", fg = "@ACC@" },
	{ name = "ste", text = "󰻫", fg = "@ACC@" },
	{ name = "step", text = "󰻫", fg = "@ACC@" },
	{ name = "stl", text = "󰆧", fg = "@ACC@" },
	{ name = "stories.js", text = "", fg = "@ACC@" },
	{ name = "stories.jsx", text = "", fg = "@ACC@" },
	{ name = "stories.mjs", text = "", fg = "@ACC@" },
	{ name = "stories.svelte", text = "", fg = "@ACC@" },
	{ name = "stories.ts", text = "", fg = "@ACC@" },
	{ name = "stories.tsx", text = "", fg = "@ACC@" },
	{ name = "stories.vue", text = "", fg = "@ACC@" },
	{ name = "stp", text = "󰻫", fg = "@ACC@" },
	{ name = "strings", text = "", fg = "@ACC@" },
	{ name = "styl", text = "", fg = "@ACC@" },
	{ name = "sub", text = "󰨖", fg = "@ACC@" },
	{ name = "sublime", text = "", fg = "@ACC@" },
	{ name = "suo", text = "", fg = "@ACC@" },
	{ name = "sv", text = "󰍛", fg = "@ACC@" },
	{ name = "svelte", text = "", fg = "@ACC@" },
	{ name = "svg", text = "󰜡", fg = "@ACC@" },
	{ name = "svgz", text = "󰜡", fg = "@ACC@" },
	{ name = "svh", text = "󰍛", fg = "@ACC@" },
	{ name = "swift", text = "", fg = "@ACC@" },
	{ name = "t", text = "", fg = "@ACC@" },
	{ name = "tbc", text = "󰛓", fg = "@ACC@" },
	{ name = "tcl", text = "󰛓", fg = "@ACC@" },
	{ name = "templ", text = "", fg = "@ACC@" },
	{ name = "terminal", text = "", fg = "@ACC@" },
	{ name = "test.js", text = "", fg = "@ACC@" },
	{ name = "test.jsx", text = "", fg = "@ACC@" },
	{ name = "test.ts", text = "", fg = "@ACC@" },
	{ name = "test.tsx", text = "", fg = "@ACC@" },
	{ name = "tex", text = "", fg = "@ACC@" },
	{ name = "tf", text = "", fg = "@ACC@" },
	{ name = "tfvars", text = "", fg = "@ACC@" },
	{ name = "tgz", text = "", fg = "@ACC@" },
	{ name = "tmpl", text = "", fg = "@ACC@" },
	{ name = "tmux", text = "", fg = "@ACC@" },
	{ name = "toml", text = "", fg = "@ACC@" },
	{ name = "torrent", text = "", fg = "@ACC@" },
	{ name = "tres", text = "", fg = "@ACC@" },
	{ name = "ts", text = "", fg = "@ACC@" },
	{ name = "tscn", text = "", fg = "@ACC@" },
	{ name = "tsconfig", text = "", fg = "@ACC@" },
	{ name = "tsx", text = "", fg = "@ACC@" },
	{ name = "ttf", text = "", fg = "@ACC@" },
	{ name = "twig", text = "", fg = "@ACC@" },
	{ name = "txt", text = "󰈙", fg = "@ACC@" },
	{ name = "txz", text = "", fg = "@ACC@" },
	{ name = "typ", text = "", fg = "@ACC@" },
	{ name = "typoscript", text = "", fg = "@ACC@" },
	{ name = "ui", text = "", fg = "@ACC@" },
	{ name = "v", text = "󰍛", fg = "@ACC@" },
	{ name = "vala", text = "", fg = "@ACC@" },
	{ name = "vert", text = "", fg = "@ACC@" },
	{ name = "vh", text = "󰍛", fg = "@ACC@" },
	{ name = "vhd", text = "󰍛", fg = "@ACC@" },
	{ name = "vhdl", text = "󰍛", fg = "@ACC@" },
	{ name = "vi", text = "", fg = "@ACC@" },
	{ name = "vim", text = "", fg = "@ACC@" },
	{ name = "vsh", text = "", fg = "@ACC@" },
	{ name = "vsix", text = "", fg = "@ACC@" },
	{ name = "vue", text = "", fg = "@ACC@" },
	{ name = "wasm", text = "", fg = "@ACC@" },
	{ name = "wav", text = "", fg = "@ACC@" },
	{ name = "webm", text = "", fg = "@ACC@" },
	{ name = "webmanifest", text = "", fg = "@ACC@" },
	{ name = "webp", text = "", fg = "@ACC@" },
	{ name = "webpack", text = "󰜫", fg = "@ACC@" },
	{ name = "wma", text = "", fg = "@ACC@" },
	{ name = "wmv", text = "", fg = "@ACC@" },
	{ name = "woff", text = "", fg = "@ACC@" },
	{ name = "woff2", text = "", fg = "@ACC@" },
	{ name = "wrl", text = "󰆧", fg = "@ACC@" },
	{ name = "wrz", text = "󰆧", fg = "@ACC@" },
	{ name = "wv", text = "", fg = "@ACC@" },
	{ name = "wvc", text = "", fg = "@ACC@" },
	{ name = "x", text = "", fg = "@ACC@" },
	{ name = "xaml", text = "󰙳", fg = "@ACC@" },
	{ name = "xcf", text = "", fg = "@ACC@" },
	{ name = "xcplayground", text = "", fg = "@ACC@" },
	{ name = "xcstrings", text = "", fg = "@ACC@" },
	{ name = "xls", text = "󰈛", fg = "@ACC@" },
	{ name = "xlsx", text = "󰈛", fg = "@ACC@" },
	{ name = "xm", text = "", fg = "@ACC@" },
	{ name = "xml", text = "󰗀", fg = "@ACC@" },
	{ name = "xpi", text = "", fg = "@ACC@" },
	{ name = "xslt", text = "󰗀", fg = "@ACC@" },
	{ name = "xul", text = "", fg = "@ACC@" },
	{ name = "xz", text = "", fg = "@ACC@" },
	{ name = "yaml", text = "", fg = "@ACC@" },
	{ name = "yml", text = "", fg = "@ACC@" },
	{ name = "zig", text = "", fg = "@ACC@" },
	{ name = "zip", text = "", fg = "@ACC@" },
	{ name = "zsh", text = "", fg = "@ACC@" },
	{ name = "zst", text = "", fg = "@ACC@" },
	{ name = "🔥", text = "", fg = "@ACC@" },
]
conds = [
	# Special files
	{ if = "orphan", text = "", fg = "@ACC@" },
	{ if = "link", text = "", fg = "@ACC@" },
	{ if = "block", text = "", fg = "@ACC@" },
	{ if = "char", text = "", fg = "@ACC@" },
	{ if = "fifo", text = "", fg = "@ACC@" },
	{ if = "sock", text = "", fg = "@ACC@" },
	{ if = "sticky", text = "", fg = "@ACC@" },
	{ if = "dummy", text = "", fg = "@ACC@" },

	# Fallback
	{ if = "dir", text = "", fg = "@ACC@" },
	{ if = "exec", text = "", fg = "@ACC@" },
	{ if = "!dir", text = "", fg = "@ACC@" },
]

# : }}}
