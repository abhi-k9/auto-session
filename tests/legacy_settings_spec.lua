local config = require("auto-session.config")

describe("legacy settings", function()
  after_each(function()
    vim.g.auto_save_enabled = nil
    vim.g.auto_session_suppress_dirs = nil
    vim.g.pre_save_cmds = nil
    vim.g.silent_restore = nil
    config.setup({})
  end)

  it("treats Vim flag numbers as booleans without changing globals or callbacks", function()
    vim.cmd("let g:auto_save_enabled = 0")
    local create = function()
      return false
    end
    config.setup({ auto_save_enabled = 1, auto_session_create_enabled = create })
    assert.False(config.auto_save)
    assert.equals(create, config.auto_create)
    assert.equals(0, vim.g.auto_save_enabled)
    vim.cmd("let g:auto_save_enabled = 1")
    config.setup({ auto_restore_enabled = 0 })
    assert.True(config.auto_save)
    assert.False(config.auto_restore)
    config.setup({ auto_save = false })
    assert.False(config.auto_save)
  end)

  it("uses the same destination for old globals and Lua options", function()
    local input = { auto_save_enabled = false, auto_session_suppress_dirs = { "/tmp" } }
    config.setup(input)
    assert.True(config.has_old_config)
    assert.False(config.auto_save)
    assert.Nil(config.options_without_defaults.auto_save_enabled)
    assert.False(input.auto_save_enabled)
    local migrated = config.options_without_defaults
    vim.g.auto_save_enabled = false
    vim.g.auto_session_suppress_dirs = { "/tmp" }
    config.setup({})
    assert.same(migrated, config.options_without_defaults)
    assert.False(vim.g.auto_save_enabled)
  end)

  it("keeps explicit modern options, then globals, then old Lua names", function()
    vim.g.auto_save_enabled = false
    config.setup({ auto_save_enabled = true })
    assert.False(config.auto_save)
    config.setup({ auto_save = true, auto_save_enabled = false })
    assert.True(config.auto_save)
    assert.True(config.has_old_config)
    assert.Nil(config.options_without_defaults.auto_save_enabled)
    vim.g.auto_save_enabled = nil
    config.setup({ auto_save = false })
    assert.False(config.auto_save)
    assert.False(config.has_old_config)
  end)

  it("imports hook globals without treating Lua-only aliases as globals", function()
    vim.g.pre_save_cmds = { "global" }
    vim.g.silent_restore = true
    config.setup({})
    assert.same({ "global" }, config.pre_save_cmds)
    assert.Nil(config.options_without_defaults.continue_restore_on_error)
    config.setup({ pre_save_cmds = { "local" }, silent_restore = false })
    assert.same({ "local" }, config.pre_save_cmds)
    assert.False(config.continue_restore_on_error)
    vim.g.pre_save_cmds = nil
    config.setup({ pre_save_cmds = { "local" } })
    assert.False(config.has_old_config)
  end)
end)
