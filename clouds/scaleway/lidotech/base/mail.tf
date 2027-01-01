# The e-mails of the admin console. Scaleway's containers can send only through this service.
# A name of its own keeps lidotech.it free for an ordinary mailbox, which needs other records.
locals {
  zone        = "lidotech.it"
  mail_domain = "posta.${local.zone}"
}

resource "scaleway_tem_domain" "mail" {
  name       = local.mail_domain
  project_id = var.project_id
  accept_tos = true
}

resource "scaleway_domain_record" "mail" {
  for_each = {
    spf   = { name = "posta", type = "TXT", data = scaleway_tem_domain.mail.spf_value }
    dkim  = { name = trimsuffix(trimsuffix(scaleway_tem_domain.mail.dkim_name, "."), ".${local.zone}"), type = "TXT", data = scaleway_tem_domain.mail.dkim_config }
    dmarc = { name = trimsuffix(trimsuffix(scaleway_tem_domain.mail.dmarc_name, "."), ".${local.zone}"), type = "TXT", data = scaleway_tem_domain.mail.dmarc_config }
    # Nobody reads what is sent to this name.
    mx = { name = "posta", type = "MX", data = scaleway_tem_domain.mail.mx_config, priority = 10 }
  }

  dns_zone = local.zone
  name     = each.value.name
  type     = each.value.type
  data     = each.value.data
  priority = try(each.value.priority, null)
  ttl      = 3600
}

resource "scaleway_tem_domain_validation" "mail" {
  domain_id = scaleway_tem_domain.mail.id
  region    = scaleway_tem_domain.mail.region
  timeout   = 600

  depends_on = [scaleway_domain_record.mail]
}
