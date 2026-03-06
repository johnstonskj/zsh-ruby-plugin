# -*- mode: sh; eval: (sh-set-shell "zsh") -*-
#
# @name ruby
# @description Plugin to set up Ruby environment variables.
# @repository https://github.com/johnstonskj/zsh-ruby-plugin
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

    local ruby_prefix=$(homebrew_formula_prefix ruby)

    @zplugins_add_to_path ruby "${ruby_prefix}/bin"

    @zplugins_envvar_save ruby LDFLAGS
    export LDFLAGS="-L${ruby_prefix}/lib ${LDFLAGS}"

    @zplugins_envvar_save ruby CPPFLAGS
    export CPPFLAGS="-I${ruby_prefix}/include ${CPPFLAGS}"

    @zplugins_envvar_save ruby PKG_CONFIG_PATH
    export PKG_CONFIG_PATH="${ruby_prefix}/lib/pkgconfig"    
}

# @internal
ruby_plugin_unload() {
    builtin emulate -L zsh

    @zplugins_envvar_restore ruby LDFLAGS
    @zplugins_envvar_restore ruby CPPFLAGS
    @zplugins_envvar_restore ruby PKG_CONFIG_PATH
}
