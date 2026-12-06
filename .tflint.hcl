plugin "terraform" {
  enabled = true
  preset  = "recommended"
}

rule "terraform_required_version" {
  enabled = true
  # Ignorar la regla dentro de los módulos locales
  exclude {
    paths = ["modules/**"]
  }
}
