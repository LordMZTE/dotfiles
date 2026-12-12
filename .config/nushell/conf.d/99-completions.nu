# Generate completions for a commmand and save them to the designated autoload directory
def gencmpl [command:string] {
  # See mzteinit for where this is coming from
  let dest = $nu.vendor-autoload-dirs | where $it has mzte-autoload.d | first
  mkdir $dest
  generate completions $command | save -f $"($dest)/cmpl-($command).nu"
}
