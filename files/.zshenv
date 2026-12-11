# .zshenv is read by every zsh (login, interactive, scripts), first.

# Keep PATH and fpath free of duplicates, however many times they are added
# to. Both the array and the string need -U, or `export PATH=...:$PATH`
# (as in .zprofile) still adds duplicates.
typeset -U PATH path FPATH fpath
