# -*- mode: sh; eval: (sh-set-shell "zsh") -*-
#
# @name: ruby
# @brief: Set environment variables for the Ruby programming language.
# @repository: https://github.com/johnstonskj/zsh-ruby-plugin
# @version: 0.1.1
# @license: MIT AND Apache-2.0
#
# ### Public Variables
#
# * `LDFLAGS`; modified to include Ruby library path.
# * `CPPFLAGS`; modified to include Ruby include path.
# * `PKG_CONFIG_PATH`; modified to include Ruby pkgconfig path.
#

############################################################################
# @section Lifecycle
# @description Plugin lifecycle functions.
#

ruby_plugin_init() {
    builtin emulate -L zsh

    local ruby_prefix="$(homebrew_formula_prefix ruby)"
    if [[ -n "${ruby_prefix}" ]]; then
        @zplugins_add_to_path ruby "${ruby_prefix}/bin"

        @zplugins_envvar_save ruby LDFLAGS
        typeset -g LDFLAGS="-L${ruby_prefix}/lib ${LDFLAGS}"

        @zplugins_envvar_save ruby CPPFLAGS
        typeset -g CPPFLAGS="-I${ruby_prefix}/include ${CPPFLAGS}"

        @zplugins_envvar_save ruby PKG_CONFIG_PATH
        typeset -g PKG_CONFIG_PATH="${ruby_prefix}/lib/pkgconfig"
    else
        log_error "zsh-ruby: could not get root directory for Ruby installation."
    fi
}

# @internal
ruby_plugin_unload() {
    builtin emulate -L zsh

    @zplugins_envvar_restore ruby LDFLAGS
    @zplugins_envvar_restore ruby CPPFLAGS
    @zplugins_envvar_restore ruby PKG_CONFIG_PATH
}
