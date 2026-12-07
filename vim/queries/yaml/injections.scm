; extends

; Azure Pipelines / Azure DevOps: highlight shell inside `bash:` steps and
; AWSShellScript/inline `inlineScript:` blocks as bash. Upstream nvim-treesitter
; yaml injections cover run/script/before_script/after_script/cmds/cmd/sh, but
; not these Azure DevOps keys, so the script bodies render as plain strings.
; `; extends` above keeps those upstream rules and adds the ones below.

; multi-line block scalar:   bash: |    /    inlineScript: |
(block_mapping_pair
  key: (flow_node) @_key
  (#any-of? @_key "bash" "inlineScript")
  value: (block_node
    (block_scalar) @injection.content
    (#set! injection.language "bash")
    (#offset! @injection.content 0 1 0 0)))

; single-line plain scalar:  bash: kubectl kustomize ... > /dev/null
(block_mapping_pair
  key: (flow_node) @_key
  (#any-of? @_key "bash" "inlineScript")
  value: (flow_node
    (plain_scalar
      (string_scalar) @injection.content)
    (#set! injection.language "bash")))
