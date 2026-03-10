# -*- mode: sh; eval: (sh-set-shell "zsh") -*-
#
# @name: ruby
# @brief: Set environment variables for the Ruby programming language.
# @repository: https://github.com/johnstonskj/zsh-ruby-plugin
# @version: 0.1.1
# @license: MIT AND Apache-2.0
#
# Public variables:
#
# * `RUBY`; plugin-defined global associative array with the following keys:
#   * \`_ALIASES\`; a list of all aliases defined by the plugin.
#   * \`_FUNCTIONS\`; a list of all functions defined by the plugin.
#   * \`_PLUGIN_DIR\`; the directory the plugin is sourced from.
# * `LDFLAGS`; modified to include Ruby library path.
# * `CPPFLAGS`; modified to include Ruby include path.
# * `PKG_CONFIG_PATH`; modified to include Ruby pkgconfig path.
#

############################################################################
# Standard Setup Behavior
############################################################################

# See https://wiki.zshell.dev/community/zsh_plugin_standard#zero-handling
0="${ZERO:-${${0:#$ZSH_ARGZERO}:-${(%):-%N}}}"
0="${${(M)0:#/*}:-$PWD/$0}"

# See https://wiki.zshell.dev/community/zsh_plugin_standard#standard-plugins-hash
declare -gA RUBY
RUBY[_PLUGIN_DIR]="${0:h}"
RUBY[_ALIASES]=""
RUBY[_FUNCTIONS]=""

############################################################################
# Internal Support Functions
############################################################################

#
# This function will add to the `RUBY[_FUNCTIONS]` list which is
# used at unload time to `unfunction` plugin-defined functions.
#
# See https://wiki.zshell.dev/community/zsh_plugin_standard#unload-function
# See https://wiki.zshell.dev/community/zsh_plugin_standard#the-proposed-function-name-prefixes
#
.ruby_remember_fn() {
    builtin emulate -L zsh

    local fn_name="${1}"
    if [[ -z "${RUBY[_FUNCTIONS]}" ]]; then
        RUBY[_FUNCTIONS]="${fn_name}"
    elif [[ ",${RUBY[_FUNCTIONS]}," != *",${fn_name},"* ]]; then
        RUBY[_FUNCTIONS]="${RUBY[_FUNCTIONS]},${fn_name}"
    fi
}
.ruby_remember_fn .ruby_remember_fn

.ruby_define_alias() {
    local alias_name="${1}"
    local alias_value="${2}"

    alias ${alias_name}=${alias_value}

    if [[ -z "${RUBY[_ALIASES]}" ]]; then
        RUBY[_ALIASES]="${alias_name}"
    elif [[ ",${RUBY[_ALIASES]}," != *",${alias_name},"* ]]; then
        RUBY[_ALIASES]="${RUBY[_ALIASES]},${alias_name}"
    fi
}
.ruby_remember_fn .ruby_remember_alias

#
# This function does the initialization of variables in the global variable
# `RUBY`. It also adds to `path` and `fpath` as necessary.
#
ruby_plugin_init() {
    builtin emulate -L zsh
    builtin setopt extended_glob warn_create_global typeset_silent no_short_loops rc_quotes no_auto_pushd

    local RUBY_PREFIX=$(homebrew_formula_prefix ruby)

    path_append_if_exists "${RUBY_PREFIX}/bin"

    export LDFLAGS="-L${RUBY_PREFIX}/lib ${LDFLAGS}"
    export CPPFLAGS="-I${RUBY_PREFIX}/include ${CPPFLAGS}"
    export PKG_CONFIG_PATH="${RUBY_PREFIX}/lib/pkgconfig"    
}
.ruby_remember_fn ruby_plugin_init

############################################################################
# Plugin Unload Function
############################################################################

# See https://wiki.zshell.dev/community/zsh_plugin_standard#unload-function
ruby_plugin_unload() {
    builtin emulate -L zsh

    # Remove all remembered functions.
    local plugin_fns
    IFS=',' read -r -A plugin_fns <<< "${RUBY[_FUNCTIONS]}"
    local fn
    for fn in ${plugin_fns[@]}; do
        whence -w "${fn}" &> /dev/null && unfunction "${fn}"
    done
    
    # Remove all remembered aliases.
    local aliases
    IFS=',' read -r -A aliases <<< "${RUBY[_ALIASES]}"
    local alias
    for alias in ${aliases[@]}; do
        unalias "${alias}"
    done
    
    # Remove the global data variable.
    unset RUBY

    # Remove this function.
    unfunction ruby_plugin_unload
}

############################################################################
# Initialize Plugin
############################################################################

ruby_plugin_init

true
