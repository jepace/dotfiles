" .vimrc — @jepace
" Cross-platform, portable, annotated Vim config. Neovim reads it too, via
" ~/.config/nvim/init.vim.
"
" NOTE: never put a "comment after a :map command. Vim takes everything up to
" the end of the line as keys to type, spaces and comment included.

" === Core Vim Settings ===
set nocompatible              " Use Vim defaults, not Vi
set encoding=utf-8            " UTF-8 encoding
filetype plugin indent on     " Enable filetype-based plugins and indenting
syntax enable                 " Turn on syntax highlighting

" === Clipboard and Undo ===
if has("clipboard")
  set clipboard=unnamedplus   " Use system clipboard (if available)
endif
set undofile                  " Persistent undo
if !has('nvim')
  " Neovim's undo files are a different format; it keeps its own under
  " ~/.local/state/nvim/undo.
  set undodir=~/.vim/undo
  if !isdirectory(&undodir)
    call mkdir(&undodir, 'p')
  endif
endif
set noswapfile                " Don't write .swp files

" === Display and UI ===
set number relativenumber     " Show line numbers and relative numbers
set showcmd                   " Show command in bottom bar
set signcolumn=yes            " Keep signcolumn visible
set colorcolumn=80            " Highlight column 80
set cursorline                " Highlight the current line
set mouse=a                   " Enable mouse support
" Truecolor only where the terminal can do it (not the FreeBSD console)
if has('termguicolors') &&
      \ (has('nvim') || $COLORTERM =~# 'truecolor\|24bit' || exists('$TMUX')
      \  || exists('$WT_SESSION'))
  set termguicolors
endif

" === Tabs, Indents, Wrapping ===
set tabstop=4 shiftwidth=4 softtabstop=4 expandtab " 4-space tabs
" autoindent + the filetype indent rules. (smartindent would also force
" lines starting with # to column 0, which mangles shell and Python.)
set autoindent
set whichwrap+=<,>,h,l                           " Move past line boundaries
set backspace=indent,eol,start                   " Make backspace behave sanely
set formatoptions+=j                             " Remove comment leader when joining lines
set matchpairs+=<:>                              " Add angle brackets for % match

" === Scrolling and Windows ===
set scrolloff=8 sidescrolloff=5 " Keep cursor away from the edges
set splitbelow splitright      " Open new splits below/right

" === Searching ===
set hlsearch incsearch         " Highlight and live update
set ignorecase smartcase       " Case-insensitive unless caps used

" === Performance ===
set updatetime=300             " Reduce CursorHold delay
set timeoutlen=500             " Time to finish a mapping like ,w
set ttimeoutlen=10             " Fast Esc (key codes, not mappings)
set hidden                     " Allow background buffers

" === Wildmenu (command-line completion) ===
set wildmenu
set wildmode=longest:full,full
set shortmess+=c

" === Plugins (vim-plug) ===
" Neovim's init.vim puts ~/.vim on the runtimepath, so both share this.
let s:plug_path = expand('~/.vim/autoload/plug.vim')
let s:plug_url = 'https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'
if !filereadable(s:plug_path) && (executable('curl') || executable('fetch'))
  echo "Installing vim-plug..."
  call mkdir(fnamemodify(s:plug_path, ':h'), 'p')
  if executable('curl')
    silent execute '!curl -fLo ' . shellescape(s:plug_path) . ' ' . s:plug_url
  else
    " FreeBSD base has fetch(1), not curl
    silent execute '!fetch -qo ' . shellescape(s:plug_path) . ' ' . s:plug_url
  endif
  autocmd VimEnter * PlugInstall --sync | source $MYVIMRC
endif

" Without vim-plug (no curl/fetch, offline), skip plugins rather than erroring.
if filereadable(s:plug_path)
  call plug#begin('~/.vim/plugged')

  " Interface
  Plug 'vim-airline/vim-airline'              " Lean status/tabline
  Plug 'vim-airline/vim-airline-themes'       " Themes for airline
  Plug 'morhetz/gruvbox'
  Plug 'mhinz/vim-startify'                   " Fancy start screen with MRU

  " Files and Navigation
  Plug 'preservim/nerdtree'                   " File browser panel
  Plug 'junegunn/fzf', { 'do': { -> fzf#install() } } " Fuzzy finder binary
  Plug 'junegunn/fzf.vim'                     " Vim integration for FZF

  " Coding
  if executable('go')
    Plug 'fatih/vim-go', { 'do': ':GoUpdateBinaries' } " Full-featured Go dev
  endif
  Plug 'Yggdroot/indentLine'                  " Visual guide for indentation

  " LSP & IntelliSense
  if has('nvim') || v:version >= 900
    if executable('node')
      Plug 'neoclide/coc.nvim', {'branch': 'release'}
    else
      Plug 'prabirshrestha/vim-lsp'
      Plug 'mattn/vim-lsp-settings'            " :LspInstallServer per language
      Plug 'prabirshrestha/asyncomplete.vim'
      Plug 'prabirshrestha/asyncomplete-lsp.vim' " feed LSP results to the popup
    endif
  endif

  Plug 'wellle/tmux-complete.vim'             " Autocompletion across tmux panes

  " Text Handling
  Plug 'machakann/vim-highlightedyank'        " Highlight yanked text briefly
  Plug 'rhysd/open-pdf.vim'                   " View PDFs (for LaTeX etc)
  Plug 'dbeniamine/cheat.sh-vim'              " Query cheat.sh from Vim
  Plug 'vimwiki/vimwiki'                      " Personal wiki and note-taking
  if executable('task')
    Plug 'farseer90718/vim-taskwarrior'       " Integrate Taskwarrior
  endif

  " Tmux Navigation: Ctrl-h/j/k/l move between vim splits and tmux panes
  Plug 'christoomey/vim-tmux-navigator'

  call plug#end()
endif

function! s:Has(plugin) abort
  return exists('g:plugs') && has_key(g:plugs, a:plugin)
        \ && isdirectory(g:plugs[a:plugin].dir)
endfunction

" === Mappings ===
let mapleader=","

" Save, quit, file tree, reload config
nnoremap <leader>w :w<CR>
nnoremap <leader>q :q<CR>
nnoremap <leader>e :NERDTreeToggle<CR>
nnoremap <leader>s :source $MYVIMRC<CR>

" Yank to end of line, like D and C
nnoremap Y y$
" Keep search matches centered (zv opens folds)
nnoremap n nzzzv
nnoremap N Nzzzv
" Join lines without moving the cursor
nnoremap J mzJ`z

" Better insert-mode undo chunks
inoremap , ,<C-g>u
inoremap . .<C-g>u
inoremap ! !<C-g>u
inoremap ? ?<C-g>u

" Move lines up/down. (Normal-mode Ctrl-j/k belong to vim-tmux-navigator.)
vnoremap J :m '>+1<CR>gv=gv
vnoremap K :m '<-2<CR>gv=gv
inoremap <C-j> <Esc>:m .+1<CR>==gi
inoremap <C-k> <Esc>:m .-2<CR>==gi

" FZF
nnoremap <C-p> :Files<CR>
nnoremap <C-b> :Buffers<CR>
nnoremap <C-t> :Tags<CR>

" Esc leaves terminal mode (Neovim)
if has('nvim')
  tnoremap <Esc> <C-\><C-n>
endif

" coc.nvim: completion menu and the usual LSP keys
if s:Has('coc.nvim')
  inoremap <silent><expr> <Tab>   coc#pum#visible() ? coc#pum#next(1) : "\<Tab>"
  inoremap <silent><expr> <S-Tab> coc#pum#visible() ? coc#pum#prev(1) : "\<C-h>"
  inoremap <silent><expr> <CR>    coc#pum#visible() ? coc#pum#confirm() : "\<C-g>u\<CR>"
  nmap <silent> gd <Plug>(coc-definition)
  nmap <silent> gr <Plug>(coc-references)
  nmap <silent> [g <Plug>(coc-diagnostic-prev)
  nmap <silent> ]g <Plug>(coc-diagnostic-next)
  nmap <leader>rn <Plug>(coc-rename)
  nnoremap <silent> K :call CocActionAsync('doHover')<CR>
endif

" vim-lsp: same keys
if s:Has('vim-lsp')
  inoremap <expr> <Tab>   pumvisible() ? "\<C-n>" : "\<Tab>"
  inoremap <expr> <S-Tab> pumvisible() ? "\<C-p>" : "\<S-Tab>"
  augroup my_lsp
    autocmd!
    autocmd User lsp_buffer_enabled nmap <buffer> gd <Plug>(lsp-definition)
    autocmd User lsp_buffer_enabled nmap <buffer> gr <Plug>(lsp-references)
    autocmd User lsp_buffer_enabled nmap <buffer> [g <Plug>(lsp-previous-diagnostic)
    autocmd User lsp_buffer_enabled nmap <buffer> ]g <Plug>(lsp-next-diagnostic)
    autocmd User lsp_buffer_enabled nmap <buffer> <leader>rn <Plug>(lsp-rename)
    autocmd User lsp_buffer_enabled nmap <buffer> K <Plug>(lsp-hover)
  augroup END
endif

" === Plugin Configs ===
set background=dark
try
  colorscheme gruvbox
catch
  " built-in fallback until plugins are installed
  silent! colorscheme habamax
endtry
let g:airline_theme='gruvbox'
let g:airline_powerline_fonts=1

let g:NERDTreeShowHidden=1

let g:vimwiki_list = [{'path': '~/PaceHouse/vimwiki/',
                      \ 'path_html': '~/public_html/wiki/',
                      \ 'auto_export': 1 }]

let g:coc_global_extensions = ['coc-json', 'coc-tsserver', 'coc-pyright']

" === WSL: yanks go to the Windows clipboard ===
" (Vim's own clipboard support needs X, which WSL usually doesn't have.)
if !has('clipboard') && executable('clip.exe')
  augroup my_wsl_yank
    autocmd!
    autocmd TextYankPost * if v:event.operator ==# 'y' |
          \ call system('clip.exe', join(v:event.regcontents, "\n")) | endif
  augroup END
endif

" === Autocommands ===
" In a group with autocmd! so ,s (reload) doesn't stack up duplicates.
augroup my_vimrc
  autocmd!
  autocmd VimEnter * if argc() == 0 && exists(':NERDTree') | NERDTree | endif
  autocmd FileType gitcommit setlocal spell textwidth=72
  autocmd FileType markdown setlocal spell textwidth=80
augroup END

" This machine only (not in the repo)
if filereadable(expand('~/.vimrc.local'))
  source ~/.vimrc.local
endif
