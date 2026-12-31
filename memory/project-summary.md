goals:
- control plane for OpenSpec workspace
- pinned SHAs, no floating refs

workflows:
- opsx-flux-explorer → propose → apply → archive
- promote specs/rules deltas to openspec-store PR

constraints:
- no artifacts/ directory
- projected paths read-only in execution plane
- snooze.json = {} on main
