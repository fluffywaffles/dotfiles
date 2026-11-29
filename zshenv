#--------
# system
#--------

# ensure that we load the nix-daemon.sh configuration file when it exists
#
# the nix installer automatically appends these lines to /etc/zshrc, but
# when macOS is upgraded, /etc/zshrc is overwritten and the lines are lost
#
# this is technically platform-specific, but we need it in zshenv so it is
# sourced regardless of the interactivity of the shell
#
if [[ -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]]; then
  source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
fi

#----------------------
# general zsh settings
#----------------------

#
# wide-ranging default settings
# man://zshoptions(1)
#
# • changing directories
setopt auto_cd            # [-J] if a command is a directory, `cd {dir}`
setopt auto_pushd         # [-N] automatically pushd when cd
setopt pushd_ignore_dups  # don't push duplicates onto dirstack
setopt chase_links        # [-w] follow symlinks when changing directory
# • completion
setopt auto_param_slash   # <default> add slashes when completing paths
setopt auto_remove_slash  # <default> remove last slash of completed path
setopt list_types         # <default> show type markers of file candidates
setopt no_list_ambiguous  # show menu even if unambiguous prefix [1]
setopt complete_in_word   # complete partial words, e.g. mk|r<tab> → mkdir
setopt globcomplete       # interpret * as part of completion in a word
# • globbing
setopt extended_glob      # extended globbing, eg. *~*.txt (exclude *.txt)
setopt glob_star_short    # **.js expands to **/*.js; same for ***
setopt numeric_glob_sort  # numeric file names expand sorted numerically
# • history
setopt extended_history   # add timestamp to histfile entries
setopt hist_find_no_dups  # don't display duplicates in history expansion
setopt hist_ignore_space  # [-g] commands with leading space are not saved
setopt hist_no_functions  # don't store function definitions
setopt hist_no_store      # don't store `history` invocations in history
setopt hist_save_no_dups  # don't save dups within the same session
setopt hist_verify        # don't execute expanded history right away
setopt share_history      # see commands from other still-running sessions
# • initialization
setopt no_global_rcs      # [-d] don't source startup files from /etc
# • input / output
setopt correct            # <default> suggest corrections for commands
setopt no_clobber         # > won't truncate but >| or >! will
setopt no_flow_control    # no start/stop (C-S/C-Q) control sequences
# • job control
setopt long_list_jobs     # [-R] print job notifications in long format
# • prompting
setopt prompt_subst       # command subst, arith & param expn in [R]PROMPT
setopt transient_rprompt  # rprompt only shows on current ineractive line
# • scripts and functions
setopt pipe_fail          # sets $? to non-zero if any pipe element fails
setopt warn_create_global # warn on creating globals except `typeset -g`
# • shell emulation
setopt append_create      # >> creates new files despite no_clobber
# • zsh line editor (zle)
setopt no_beep            # don't fucking beep
# • claude code's bash tool, never a script it runs: an unmatched glob stays a
#   word, and `| head` cutting a pipe short does not fail the command
if [[ -n ${CLAUDECODE} && -n ${ZSH_EXECUTION_STRING} ]]; then
  setopt no_nomatch
  unsetopt pipe_fail
fi
# options notes
#
# [1] no_list_ambiguous
#     this means that, with node and node-gyp installed,
#       $ no<tab>
#     will expand to:
#       $ node
#     BUT instead of stopping, a menu shows for further disambiguation:
#       $ node
#         node node-gyp
#     with the default setting, list_ambiguous, <tab> must be pressed
#     again to continue completing and to eventually get node-gyp.
#

#
# misc. zsh environment variable parameters
# man://zshparam(1) (section: PARAMETERS USED BY THE SHELL)
#
export LANG="en_US.UTF-8"
export LC_ALL="en_US.UTF-8"
export HISTFILE="${HOME}/.zsh_history"
export DIRSTACKSIZE=100      # keep 100 entries in the directory stack
export HISTSIZE=50000        # keep 50k lines of internal session history
export SAVEHIST=${HISTSIZE}  # and the same in the shared ${HISTFILE}
export LISTMAX=0             # ask before listing if it won't fit onscreen
unset NULLCMD                # error on redirection with no command

# nvim pls
export EDITOR="nvim"

# Use neovim as Manpager
export MANPAGER="nvim +':Man!'"

# Set configuration home directory for freedesktop user
export XDG_CONFIG_HOME="${HOME}/.config"

export VIEB_WINDOW_FRAME=true

# turn on shared prompt history for elixir's IEx REPL and erlang
# and bump up the size of the saved history to ~1mb (ordinarly 512kb)
export ERL_AFLAGS="-kernel shell_history enabled -kernel shell_history_file_bytes 1024000"

# stop idle schedulers busy-waiting, which costs CPU with many BEAMs running
export ELIXIR_ERL_OPTIONS="${ELIXIR_ERL_OPTIONS:-+sbwt none +sbwtdcpu none +sbwtdio none}"

# keep Claude Code's temp files on disk, not in /tmp's RAM and swap; its shells get claude-{uid}
# under it as TMPDIR only while that path is at most 44 bytes
export CLAUDE_CODE_TMPDIR=${HOME}/.cache/cct

typeset -gxT FZF_DEFAULT_OPTS fzf_default_opts ' '
export FZF_DEFAULT_COMMAND='ag -g ""'
export FZF_CTRL_T_COMMAND="${FZF_DEFAULT_COMMAND}"
fzf_default_opts=(
  --scheme=path
  --tiebreak=chunk,length,begin
)

typeset -gxT TIMEFMT timefmt ' '
timefmt=(
  "%J"              # job name
  "%mU user"        # time spent in user-mode in milliseconds
  "%mS system"      # time spent in kernel-mode in milliseconds
  "%mE (%*E) total" # total time in milliseconds and hh:mm:ss.ttt
  "─"               # spacer between time and resource usage
  "max cpu %P"      # max cpu percentage
  "─"               # spacer between cpu and memory
  "max RSS %Mkb"    # max resident set size in kilobytes
)
# zle: shells sometimes need a margin on the RPROMPT, but not in tmux
export ZLE_RPROMPT_INDENT=$((!${+TMUX}))
# zle: which characters should be removed during completion? (not pipe)
export ZLE_REMOVE_SUFFIX_CHARS=$' \t\n;&'

#---------------
# system colors
#---------------

# make ls colors consistent
#
# color is a semicolon-delimited list of attributes for each match
#   man://console_codes(4)
#
# attributes for effects and 16 colors
#   fx 0{0=none  1=bold     2=dim     3=italic    4=underscore
#        5=blink 6=<unused> 7=reverse 8=concealed 9=strikeout}
#   fg 3{0=black 1=red 2=green 3=yellow 4=blue 5=magenta 6=cyan 7=white}
#   bg 4{0=black 1=red 2=green 3=yellow 4=blue 5=magenta 6=cyan 7=white}
#
# NOTE that italic, concealed, and strikeout are not documented in
# console_codes and are not supported by all terminal emulators.
#
# additional codes 38 (fg) and 48 (bg) suppport 8- and 24-bit colors:
#   {38,48};5;x      -  8-bit  (256) color, x is in 0..255
#   {38,48};2;r;g;b  -  24-bit (rgb) color, each of r, g, b is in 0..255
#
# a complete escape is written:
#   [<parameters>m
# for example, a bright pastel-y purple:
#   [38;2;255;150;255m
#
# in zsh, codes can be tested using literal escape sequences in %{...%}:
#   print -P '%{[38;2;255;150;255m%}hello, purple!%{[0m%}'
#
# sharkdp/vivid provides a great reference for file codes (like pi=fifo):
#   https://github.com/sharkdp/vivid/blob/master/config/filetypes.yml
# otherwise i think you just have to reverse-engineer them from dircolors.
#
# TODO(jordan): use more than 16 colors when available
#
typeset -gxT LS_COLORS ls_colors ':'
ls_colors=(
  "rs=0"        # reset
  "di=01;34"    # directory
  "ln=01;36"    # link
  "mh=00"       # multihardlink
  "pi=40;33"    # fifo
  "so=01;35"    # socket
  "do=01;35"    # door [?]
  "bd=40;33;01" # block device driver
  "cd=40;33;01" # character device driver
  "or=40;31;01" # orphan (broken symlink, non-stat-able file)
  "mi=00"       # missing [?]
  "su=37;41"    # setuid (file with u+s)
  "sg=30;43"    # setgid (file with g+s)
  "ca=30;41"    # capability (file with capability [?])
  "tw=30;42"    # sticky other-writable (file with +t and o+w)
  "ow=34;42"    # other-writable non-sticky (file with o+w)
  "st=37;44"    # sticky (+t) and not other-writable
  "ex=01;32"    # executable (file with +x)
  # begin file extension based color patterns
  "*.tar=01;31"
  "*.tgz=01;31"
  "*.arc=01;31"
  "*.arj=01;31"
  "*.taz=01;31"
  "*.lha=01;31"
  "*.lz4=01;31"
  "*.lzh=01;31"
  "*.lzma=01;31"
  "*.tlz=01;31"
  "*.txz=01;31"
  "*.tzo=01;31"
  "*.t7z=01;31"
  "*.zip=01;31"
  "*.z=01;31"
  "*.dz=01;31"
  "*.gz=01;31"
  "*.lrz=01;31"
  "*.lz=0"
)

#-------------------------
# zsh modules, completion
#-------------------------

# zshmodules
# loads the zstyle, zformat, zparseopts, zregexparse builtins
zmodload zsh/zutil
# zpty runs interactive commands non-interactively, used by deoplete-zsh
zmodload zsh/zpty
# extends completion with colors, highlighting of selection, scrolling...
zmodload zsh/complist

# complist is configured with styles of the format:
#   :completion:{function}:{completer}:{command}:{argument}:{tag}
zstyle ':completion:*:*:*:*:*' menu select        # always use complist
zstyle ':completion:*' list-colors "${LS_COLORS}" # same colors as ls
zstyle ':completion:*' use-cache yes              # cache candidates

# use a custom command for completing processes
#   -u ${USERNAME}    effectively owned by me, even indirectly via fork
#   -ww               drawn with with unlimited width to fill the screen
#   -o pid,user,comm  with columns for pid, user, and process name (comm)
process_complete_command="ps -ww -u ${USERNAME} -o pid,user,comm"
zstyle ':completion:*:*:*:*:processes' command ${process_complete_command}

# TODO(jordan): recreate COMPLETION_WAITING_DOTS functionality?
# ~/.oh-my-zsh/lib/completion.zsh:61

#------------
# base paths
#------------

# default path, very POSIX
export path=(/usr/local/sbin /usr/local/bin /usr/sbin /usr/bin /sbin /bin)

# add user-home-local binaries to path
export path=(${HOME}/.local/bin ${path})

# Run the last known good Claude Code dial-a-waffle keeps, ahead of the self-updating install
export path=(${HOME}/.local/share/dial-a-waffle/claude-code/lkg ${path})

# if nix is installed, make sure we add the `nix` binary + friends
# TODO: is this needed since we source nix-daemon.sh above?
# TODO: does this duplicate adding "nix profile binaries" below? (symlink)
if [[ -d /nix/var/nix/profiles/default/bin ]]; then
  export path=(/nix/var/nix/profiles/default/bin ${path})
fi

# Add custom zsh functions and completions to path so we can autoload them
export fpath=(
  ${HOME}/.local/zsh-functions
  ${HOME}/.local/zsh-completions
  ${fpath}
)

# Add nix profile binaries, if ~/.nix-profile link exists
if [[ -L ${HOME}/.nix-profile ]]; then
  export path=(${HOME}/.nix-profile/bin ${path})
fi

#-----------
# autoloads
#-----------

# autoload some git worktree magic functions
autoload git-worktree-root
autoload git-worktree-find-for-branch

# perform compinit as late as possible, as it may override other settings;
# only an interactive shell completes words
if [[ -o interactive ]]; then
  autoload -U compinit && compinit
  autoload -U bashcompinit && bashcompinit # also load bash completions
fi

#
# autoload custom text effects and colors functions. colorfx provides:
#   $fg, $bg, $fx, $codes, fg-rgb(), bg-rgb()
#   fgls-16 fgls-256   list foreground examples for 16 and 256 color
#   bgls-16 bgls-256   list background examples for 16 and 256 color
#   cls-24bit-square   enumerate rgb colors in a (127x, 50y)ish square
#
# basically a mashup of the best ideas from zshcontrib/colors and
# spectrum.zsh.
#
autoload -U colorfx && colorfx

# use vcs_info for git prompt information, ships with zsh in zshcontrib
autoload -U vcs_info

#
# vcs_info is configured with styles of the format:
#   :vcs_info:{vcs}:{user-context}:{repo-root}
#
# generally speaking, {user-context} is rarely used.
# {repo-root} can be used to set custom styles for specific repos.
#
zstyle ':vcs_info:*' enable git    # only enable git repos, not bzr, etc.
zstyle ':vcs_info:*' max-exports 3 # export 3 ${vcs_info_msg_N_} variables
zstyle ':vcs_info:git:*' stagedstr   1 # %c=1 if staged changes found
zstyle ':vcs_info:git:*' unstagedstr 1 # %u=1 if unstaged changes found
zstyle ':vcs_info:git:*' formats '%b' '%c' '%u' # branch, staged, unstaged
zstyle ':vcs_info:git:*' check-for-changes true # yes, compute %c and %u
zstyle ':vcs_info:git:*:*' check-untracked true # can turn off per-repo

#----------
# vcs-info
#----------

#
# parse-vcs-info()
#
# parse ${vcs_info_msg_N_} variables into an associative array, vcs
#   [branch]            branch name, if in a git repo; else, null
#   [untracked_files]   list of untracked files (NOTE: may be slow)
#   [dirty]             1 if unstaged or untracked changes, else null
#   [staged]            1 if staged changes, else null
#   [unstaged]          1 if unstaged changes, else null
#   [untracked]         1 if there are untracked files, else null
#
typeset -Ag vcs=([branch]='')
function parse-vcs-info() {
  typeset -Ag vcs=(
    [branch]=${vcs_info_msg_0_}
    [untracked_files]=''
    [bare]=''
    [dirty]=''
    [staged]=${vcs_info_msg_1_}
    [unstaged]=${vcs_info_msg_2_}
    [untracked]=''
  )
  # don't continue parsing info if we can already tell we're not in a repo
  if [[ -z ${vcs[branch]} ]]; then
    return 0
  fi
  if [[ $(git rev-parse --is-bare-repository) = true ]]; then
    vcs[bare]=true
    return 0
  fi
  local git_root=$(git rev-parse --show-toplevel)
  local check_untracked
  { # compute check_untracked from default and repo styles
    local default repo
    zstyle -g default ":vcs_info:git:*:*"           check-untracked
    zstyle -g repo    ":vcs_info:git:*:${git_root}" check-untracked
    check_untracked=${repo[1]:-${default[1]}} # there's only 1 result
  }
  if [[ ${check_untracked} == true ]]; then
    vcs[untracked_files]=$(git ls-files --exclude-standard --others)
  fi
  vcs[untracked]=${vcs[untracked_files]:+1}
  vcs[dirty]=${vcs[unstaged]:-${vcs[untracked]}}
}

# set up a precmd to parse vcs into in the current working directory
function parse-vcs-info__precmd() {
  set +o warn_nested_var
  vcs_info # sets ${vcs_info_msg_N_} variables
  set -o warn_nested_var
  parse-vcs-info
}

# add the parse-vsc-info precmd to precmd hooks
precmd_functions+=(parse-vcs-info__precmd)

#---------------
# git worktrees
#---------------
# TODO(jordan): move all this stuff into ~/.local/zsh-functions ?

function git-worktree-entries {
  local prefix=${1:-'.*'}
  git worktree list --porcelain                  \
    | grep -B2 'branch'                          \
    | grep -E 'branch|worktree'                  \
    | sed -Ee 's!branch refs/heads/|worktree !!' \
    | grep -E "${prefix}"
}

# all        -a -all        --all
# remote[s]  -r -remote[s]  --remote[s]
# local      -l -local      --local {prefix}
#
# {prefix}
#   a ref name prefix can be passed after the flag to filter further
#
# e.g.
#   git-branch-list-porcelain --local jordan  # matches local jordan/ branches
#   git-branch-list-porcelain --remote origin # matches remote origin/ branches
#
function git-branch-list-porcelain {
  local prefix match mbegin mend reftype='heads'
  while true; do
    if   [[ ${1} =~ ^-*a(ll)*$      ]]; then shift; reftype='(heads|remotes)'
    elif [[ ${1} =~ ^-*r(emotes*)*$ ]]; then shift; reftype='remotes'
    elif [[ ${1} =~ ^-*l(ocal)*$    ]]; then shift; reftype='heads'
    # first non-flag argument is an additional prefix after the reftype
    elif [[ -n ${1}                 ]]; then prefix=${1}; shift
    elif [[ -z ${1}                 ]]; then break
    else
      >&2 print "ERROR: ${0}: unrecognized argument or flag: ${1}"
      return 1
    fi
  done
  prefix=${${prefix%%/}##/} # strip leading and trailing slash
  git show-ref                            \
    | grep -E "refs/${reftype}/${prefix}" \
    | sed -Ee "s~[0-9a-f]+ refs/${reftype}/~~"
}

function git-worktree-branches {
  typeset -A entries=($(git-worktree-entries ${1}))
  print -n ${(vj:\n:)entries}
}

typeset -Ag _zwb_lists=(
  [remote-branches]='git-branch-list-porcelain --remote'
  [worktree-branches]=git-worktree-branches
)

typeset -g _zwb_current_list_file="${HOME}/.cache/zwb_current_list"
typeset -g _zwb_current_list=${${(k)_zwb_lists}[1]}
if [[ -f ${_zwb_current_list_file} ]]; then
  _zwb_current_list=$(<${_zwb_current_list_file})
fi

function _zwb-toggle-list {
  # if a valid key of _zwb_lists was passed, set _zwb_current_list to it
  if [[ -n ${1} && -n ${_zwb_lists[(i)${1}]} ]]; then
    _zwb_current_list=${1}
  fi
  # check that _zwb_current_list is a valid key of _zwb_lists
  if [[ -z ${_zwb_lists[(i)${_zwb_current_list}]} ]]; then
    print -f '┯ Invalid ${_zwb_current_list}\n└ Valid lists: (%s)\n' \
      "${(k)_zwb_lists}"
    return 1
  fi
  # if a command suffix was passed, append it to the command
  if [[ -n ${2} ]]; then
    local command_suffix=${2}
  fi
  # invoke the list generation function defined at _zwb_current_list
  # do word-splitting so we can pass options (${=name})
  ${=_zwb_lists[${_zwb_current_list}]} ${=command_suffix}
  # find the index of the current list by its key name
  typeset -i index=${${(k)_zwb_lists}[(i)${_zwb_current_list}]}
  # find the next index, remembering that zsh arrays are 1-indexed
  typeset -i next_index=$((1 + ${index} % ${#_zwb_lists}))
  # get the key in the _zwb_lists associative array at the next index
  typeset next_key=${${(Ak)_zwb_lists}[${next_index}]}
  # update _zwb_current_list to the next key
  _zwb_current_list=${next_key}
  print ${_zwb_current_list} >! ${_zwb_current_list_file}
}

# hostname-specific overrides (i.e. verdure vs. hyperion vs. w/e)
if [[ -f ${HOME}/.zshenv.${HOST} ]]; then
  source ${HOME}/.zshenv.${HOST}
fi

# config other tools install for themselves, in name order
for f in ${HOME}/.zshenv.d/*.zsh(N); do
  source ${f}
done
unset f
