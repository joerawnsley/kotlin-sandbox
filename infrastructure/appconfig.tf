# 1. AppConfig Application
resource "aws_appconfig_application" "sandbox2" {
  name        = "appcpnfig_sandbox_2"
  description = "Application managed by Terraform"
}

# 2. AppConfig Environment (dev)
resource "aws_appconfig_environment" "dev" {
  name           = "dev"
  description    = "Development environment"
  application_id = aws_appconfig_application.sandbox2.id
}

# 3. Feature Flag Configuration Profile
resource "aws_appconfig_configuration_profile" "feature_flags" {
  application_id = aws_appconfig_application.sandbox2.id
  name           = "feature-flags"
  location_uri   = "hosted"
  type           = "AWS.AppConfig.FeatureFlags"
}

# 4. Hosted Configuration Version (defining the flags)
resource "aws_appconfig_hosted_configuration_version" "flags_version" {
  application_id           = aws_appconfig_application.sandbox2.id
  configuration_profile_id = aws_appconfig_configuration_profile.feature_flags.configuration_profile_id
  description              = "Initial version with test_flag_1 and test_flag_2"
  content_type             = "application/json"

  content = jsonencode({
    version = "1"
    flags = {
      test_flag_1 = {
        name = "test_flag_1"
      }
      test_flag_2 = {
        name = "test_flag_2"
      }
    }
    values = {
      test_flag_1 = {
        enabled = true
      }
      test_flag_2 = {
        enabled = false
      }
    }
  })
}

# 5. Deployment Strategy (Immediate deployment for dev)
resource "aws_appconfig_deployment_strategy" "instant" {
  name                           = "instant-deployment"
  deployment_duration_in_minutes = 0
  final_bake_time_in_minutes     = 0
  growth_factor                  = 100
  replicate_to                   = "NONE"
}

# 6. Deployment (Makes the configuration active in the dev environment)
resource "aws_appconfig_deployment" "dev_deployment" {
  application_id           = aws_appconfig_application.sandbox2.id
  configuration_profile_id = aws_appconfig_configuration_profile.feature_flags.configuration_profile_id
  configuration_version    = aws_appconfig_hosted_configuration_version.flags_version.version_number
  deployment_strategy_id   = aws_appconfig_deployment_strategy.instant.id
  environment_id           = aws_appconfig_environment.dev.environment_id
}