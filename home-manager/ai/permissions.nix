# Single source for tool permissions; OpenCode derives its rules from this (lib/ai-permissions.nix).
{
  allow = [
    "Bash(darwin-rebuild build *)"
    "Bash(fd *)"
    "Bash(gh api *)"
    "Bash(gh pr list *)"
    "Bash(gh pr view *)"
    "Bash(gh repo *)"
    "Bash(git add *)"
    "Bash(git branch *)"
    "Bash(git commit *)"
    "Bash(git diff *)"
    "Bash(git log *)"
    "Bash(git show *)"
    "Bash(git status)"
    "Bash(home-manager build *)"
    "Bash(jq *)"
    "Bash(ls *)"
    "Bash(mkdir *)"
    "Bash(rg *)"
    "Bash(tar *)"
    "Bash(which *)"
  ];
  deny = [
    "Bash(curl *)"
    "Read(.env)"
    "Read(credentials.json)"
    "Bash(find *)"
    "Bash(grep *)"
  ];
  ask = [
    "Bash(rm *)"
    "Bash(git rm *)"
    "Bash(git push *)"
    "Bash(gh pr create *)"
    "Bash(home-manager switch *)"
  ];
}
