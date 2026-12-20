{ lib }:

let
  parse =
    rule:
    let
      m = builtins.match "([A-Za-z]+)\\((.*)\\)" rule;
    in
    if m == null then
      null
    else
      {
        tool = lib.toLower (builtins.elemAt m 0);
        pattern = builtins.elemAt m 1;
      };

  # Claude Read denials also cover edits; OpenCode keeps the two tools separate.
  toolsFor =
    action: tool:
    if action == "deny" && tool == "read" then
      [
        "read"
        "edit"
      ]
    else
      [ tool ];

  collect =
    action: rules:
    lib.foldl' (
      acc: rule:
      let
        p = parse rule;
      in
      if p == null then
        acc
      else
        lib.foldl' (
          a: t:
          a
          // {
            ${t} = (a.${t} or { }) // {
              ${p.pattern} = action;
            };
          }
        ) acc (toolsFor action p.tool)
    ) { } rules;
in
# Later actions win on a shared pattern, matching OpenCode's last-rule-wins order.
claude:
lib.foldl' (acc: action: lib.recursiveUpdate acc (collect action (claude.${action} or [ ]))) { } [
  "allow"
  "ask"
  "deny"
]
