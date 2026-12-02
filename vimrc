set tags=./tags;
set tabstop=2
set shiftwidth=2
set noexpandtab

set ignorecase
set smartcase
set incsearch

set number
set relativenumber

set ruler

syntax enable

"colo molokai

let $BASH_ENV="~/.vim/vim_bash"

set scrolloff=4

packadd! editorconfig

let data_dir = has('nvim') ? stdpath('data') . '/site' : '~/.vim'
if empty(glob(data_dir . '/autoload/plug.vim'))
  silent execute '!curl -fLo '.data_dir.'/autoload/plug.vim --create-dirs  https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'
  autocmd VimEnter * PlugInstall --sync | source $MYVIMRC
endif

" Disable all LSP interference
let g:lsp_diagnostics_enabled = 1
let g:lsp_diagnostics_echo_cursor = 1
let g:lsp_diagnostics_signs_enabled = 1
let g:lsp_diagnostics_highlights_enabled = 0
let g:lsp_diagnostics_virtual_text_enabled = 0
let g:lsp_completion_enabled = 0
let g:lsp_signature_help_enabled = 0
set completeopt-=preview

let g:lsp_log_verbose = 1
let g:lsp_log_file = expand('~/vim-lsp.log')

call plug#begin('~/.vim/plugged')

Plug 'arzg/vim-colors-xcode'

Plug 'lervag/vimtex'
let g:tex_flavor='latex'
let g:vimtex_view_method='zathura'
let g:vimtex_quickfix_mode=0
set conceallevel=0
let g:tex_conceal='abdmg'

if v:version >= 800
  Plug 'sirver/ultisnips'
  let g:UltiSnipsExpandTrigger = '<tab>'
  let g:UltiSnipsJumpForwardTrigger = '<tab>'
  let g:UltiSnipsJumpBackwardTrigger = '<s-tab>'
endif

Plug 'prabirshrestha/vim-lsp'

Plug 'tpope/vim-fugitive'

call plug#end()

" setlocal spell
" set spelllang=en_gb
" inoremap <C-l> <c-g>u<Esc>[s1z=`]a<c-g>u

" VimTeX highlight groups
hi texCmd guifg=#ad3da4 guibg=NONE gui=NONE ctermfg=127 ctermbg=NONE cterm=NONE
hi! link texMathEnvArgName texEnvArgName
hi! link texMathZone LocalIdent
hi! link texMathZoneEnv texMathZone
hi! link texMathZoneEnvStarred texMathZone
hi! link texMathZoneX texMathZone
hi! link texMathZoneXX texMathZone
hi! link texMathZoneEnsured texMathZone

" Small tweaks
hi! link QuickFixLine Normal
hi! link qfLineNr Normal
hi! link EndOfBuffer LineNr
hi! link Conceal LocalIdent

inoremap <C-f> <Esc>: silent exec '.!inkscape-figures create "'.getline('.').'" "'.b:vimtex.root.'/figures/"'<CR><CR>:w<CR>
nnoremap <C-f> : silent exec '!inkscape-figures edit "'.b:vimtex.root.'/figures/" > /dev/null 2>&1 &'<CR><CR>:redraw!<CR>

nnoremap <C-d> <Esc>:term python3 -m pdb % <CR>
nnoremap <C-p> <Esc>:!python3 % <CR>


" https://stackoverflow.com/questions/18036447/how-do-i-activate-a-colorscheme-when-i-load-a-specific-file-in-vim
function! FTColors()
    if &filetype == "tex" || &filetype == "markdown"
        colorscheme xcodelight
    else
        colorschem xcodedark
    endif
endfunction

autocmd BufNew,BufEnter * call FTColors()

" Register clangd
if executable('clangd')
    au User lsp_setup call lsp#register_server({
        \ 'name': 'clangd',
        \ 'cmd': {server_info->['clangd',
        \   '--background-index',
        \   '--header-insertion=never',
        \   '--query-driver=/opt/rh/gcc-toolset-12/root/usr/bin/c++']},
        \ 'whitelist': ['c', 'cpp'],
        \ })
endif

if executable('pylsp')
  au User lsp_setup call lsp#register_server({
    \ 'name': 'pylsp',
    \ 'cmd': {server_info -> ['pylsp']},
    \ 'allowlist': ['python'],
    \ })
endif

" Set up keybindings when LSP is active
function! s:on_lsp_buffer_enabled() abort
    nmap <buffer> gd <plug>(lsp-definition)
    nmap <buffer> gD <plug>(lsp-declaration)
    nmap <buffer> gr <plug>(lsp-references)
    nmap <buffer> K <plug>(lsp-hover)
    nmap <leader>le :LspNextError<CR>
endfunction

augroup lsp_install
    au!
    autocmd User lsp_buffer_enabled call s:on_lsp_buffer_enabled()
augroup END

set signcolumn=no

" Backspace in insert mode deletes previous word
inoremap <BS> <C-W>

" To search
" 	:grep -w <C-r><C-w> -- src/
" To navigate
" :cn       " next match
" :cp       " previous match
" :copen    " show all matches
set grepprg=git\ grep\ -n\ --no-color
set grepformat=%f:%l:%m
