{ ... }:
{
  programs.vim = {
    enable = true;
    defaultEditor = true;

    settings = {
      number = true;
      expandtab = true;
      tabstop = 2;
      shiftwidth = 2;
      mouse = "a";
    };

    extraConfig = ''
      syntax on
      set wildmenu

      set undofile
      set undodir=~/.vim/undodir

      set incsearch
      set hlsearch

      set ignorecase
      set smartcase

      set tabstop=8 softtabstop=0 expandtab shiftwidth=4 smarttab
      set autoindent

      set number
      set colorcolumn=80

      set ruler
      set cursorline

      set scrolloff=4
      set backspace=indent,eol,start

      set listchars=tab:>\ ,trail:-,extends:>,precedes:<,nbsp:+
    '';
  };
}
