local extra_schemas = {
  {
    description = "GitHub Actions Workflows",
    fileMatch = "/.github/workflows/*",
    name = "GitHub Actions Workflows",
    url = "https://json.schemastore.org/github-workflow.json",
  },
  {
    description = "Pre-commit config",
    fileMatch = ".pre-commit-config.yaml",
    name = "Pre-commit config",
    url = "https://json.schemastore.org/pre-commit-config.json",
  },
  {
    description = "Pre-commit hooks config",
    fileMatch = ".pre-commit-hooks.yaml",
    name = "Pre-commit hooks",
    url = "https://json.schemastore.org/pre-commit-hooks.json",
  },
  {
    description = "Cloud-init",
    fileMatch = "user-data.yml",
    name = "Cloud-init",
    -- luacheck: ignore 631
    url = "https://raw.githubusercontent.com/canonical/cloud-init/main/cloudinit/config/schemas/versions.schema.cloud-config.json",
  },
}

---@type vim.lsp.Config
return {
  settings = {
    yaml = {
      schemas = Prequire("schemastore").yaml.schemas({
        extra = extra_schemas,
      }),
      format = {
        enable = false,
        singleQuote = false,
        bracketSpacing = true,
      },
    },
    redhat = {
      telemetry = {
        enabled = false,
      },
    },
  },
}
