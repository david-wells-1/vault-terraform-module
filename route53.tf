resource "aws_route53_record" "vault" {
  zone_id = var.hosted_zone_id
  name    = "${var.name}.${var.domain_name}"
  type    = "CNAME"
  ttl     = "60"
  records = [aws_lb.vault.dns_name]
}

resource "aws_route53_record" "vault_certificate" {
  for_each = {
    for dvo in aws_acm_certificate.vault.domain_validation_options : dvo.domain_name => {
      name    = dvo.resource_record_name
      record  = dvo.resource_record_value
      type    = dvo.resource_record_type
      zone_id = var.hosted_zone_id
    }
  }

  allow_overwrite = true
  name            = each.value.name
  records         = [each.value.record]
  ttl             = 60
  type            = each.value.type
  zone_id         = each.value.zone_id
}
