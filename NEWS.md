# Release Notes
## Version v26.8.3 (in progress)

## Version v26.8.2 (24.12.2026)
* Add `add-audience-mapper-to-login-clients.sh` to add the audience mapper to login and impersonation clients of existing tenants, so token introspection works with the Keycloak 26.6+ audience check (KEYCLOAK-118)
* Update to Keycloak 26.8.4 and folio-keycloak-plugin to 26.8.4 (KEYCLOAK-142)

## Version v26.8.1 (23.11.2026)
* Update to Keycloak 26.8.2 and folio-keycloak-plugin to 26.8.2 (KEYCLOAK-137)
  - Upgrade note: a rolling upgrade is not supported. Stop all Keycloak nodes and start the new version together (recreate deployment): Keycloak 26.8.2 adds a client registration policy and an Admin API audience check that older nodes do not know.
* Update folio-keycloak-plugin to 26.8.3: no "Restart login" link after a failed login of a member tenant user (KEYCLOAK-140)

## Version v26.8.0 (16.10.2026)
* Update to Keycloak 26.8.0 and folio-keycloak-plugin to 26.8.0 (KEYCLOAK-136)
* All Login Layouts : Landmark aria issues (KEYCLOAK-131)
* All Layouts | Login - FOLIO Logo has poor alt text (KEYCLOAK-127)
* Verification - All Login Layouts - Indicate that username and password fields are required  (KEYCLOAK-130)
* All Login Layouts | Verify that login error message is announced by screenreader (KEYCLOAK-129)
* Add DeployConfig.json to folio-keycloak (ADR-0013 Configuration Management) (KEYCLOAK-133)

## Version `v26.7.1
* Add Verify Keycloak Upgrade Candidate workflow to build and verify Keycloak upgrade candidates automatically, and require a successful run for the current commit before keycloak-upgrade-gate allows merge
* Update to Keycloak 26.7.3 and folio-keycloak-plugin to 26.7.2
* Add DeployConfig.json to folio-keycloak (ADR-0013 Configuration Management) ([KEYCLOAK-133](https://folio-org.atlassian.net/browse/KEYCLOAK-133))

## Version `v26.7.0` (28.07.2026)
* Update to Keycloak 26.7.0 and folio-keycloak-plugin to 26.7.0 (KEYCLOAK-124)

## Version `v26.6.0` (15.06.2026)
* Add configurable admin credentials and dev-mode support to Keycloak startup scripts (APPPOCTOOL-37)
* Update to Keycloak 26.6.2 and folio-keycloak-plugin to 26.6.0 (KEYCLOAK-112)
* Enable `KC_SPI_LOGIN_PROTOCOL__OPENID_CONNECT__ALLOW_TOKEN_INTROSPECTION_WITHOUT_AUDIENCE_CHECK=true` and `KC_SPI_LOGIN_PROTOCOL__OPENID_CONNECT__ALLOW_USERINFO_WITH_LIGHTWEIGHT_ACCESS_TOKEN=true` by default in the published images
  - Upgrade note: hosting providers with custom images not based on the published `folio-keycloak` image must explicitly set `KC_SPI_LOGIN_PROTOCOL__OPENID_CONNECT__ALLOW_TOKEN_INTROSPECTION_WITHOUT_AUDIENCE_CHECK=true` and `KC_SPI_LOGIN_PROTOCOL__OPENID_CONNECT__ALLOW_USERINFO_WITH_LIGHTWEIGHT_ACCESS_TOKEN=true`.
* Use sessionStorage to ensure `isConsortium` url param is respected after form submit to allow flags to persist if errors are returned. (KEYCLOAK-51).
* Reverting back to inline JS so use of global var is clearer. (KEYCLOAK-51).
* Update to Keycloak 26.6.3 and folio-keycloak-plugin to 26.6.1 (KEYCLOAK-116)
* Add consistent error message for case where user account is disabled and credentials are entered correctly (KEYCLOAK-101)
* `repair-role-policy-uuids.sh` now matches policies by referenced entity instead of by name, repairing user policies (not just role policies) and their permissions, with honest per-class reporting of anything it cannot synchronise. Keycloak is rewritten before the FOLIO transaction commits, which makes an interrupted run safe to simply re-run — no recovery mode or saved state (KEYCLOAK-125)

## Version `v26.5.4` (14.05.2026)
* Use Keycloak supported `jdbc-ping` cache discovery instead of custom JDBC_PING2 XML while preserving authorization cache size tuning via `KC_CACHE_EMBEDDED_AUTHORIZATION_MAX_COUNT`; offline session cache limits can be tuned via `KC_CACHE_EMBEDDED_OFFLINE_SESSIONS_MAX_COUNT` and `KC_CACHE_EMBEDDED_OFFLINE_CLIENT_SESSIONS_MAX_COUNT` (KEYCLOAK-111)
  - Upgrade note: deploy this change by stopping the existing Keycloak cluster before starting the new version. Avoid rolling updates that temporarily mix old custom JDBC_PING2 pods with new `jdbc-ping` pods.

## Version `v26.5.3` (06.04.2026)
* Update to Keycloak 26.5.7 and folio-keycloak-plugin to 26.5.4 (KEYCLOAK-102)

## Version `v26.5.0` (05.02.2026)
* Update compatibility documentation in README.md and NEWS.md (KEYCLOAK-96)
* Update to Keycloak 26.5.2 (KEYCLOAK-95)
* Replace hardcoded `keycloak-ecs-folio-authenticator` plugin by downloaded one 

## Version `v26.4.3` (22.12.2025)
* Include ECS authentication plugin into the FIPS Dockerfile (KEYCLOAK-93)

## Version `v26.4.2` (12.12.2025)
* Updated Bouncy Castle FIPS versions in Dockerfile-fips (KEYCLOAK-85)

## Version `v26.4.1` (10.12.2025)
* Lowercase the username (EUREKA-650)

## Version `v26.4.0` (02.12.2025)
* Updated to Keycloak 26.4.6
* Enable lightweight access token (KEYCLOAK-54)
* Changed default keystore from BCFKS to JKS (KEYCLOAK-69)
* Add keycloak upgrade workflow (KEYCLOAK-71)

## Version `v26.3.4` (21.10.2025)
* Updated to Keycloak 26.3.4
* Fixed password reset link issue with lightweight tokens (MODUSERBL-232)
* Added script to turn off lightweight token usage (KEYCLOAK-75)
* Upgrade Bouncy Castle FIPS fixing vulns (KEYCLOAK-71)

## Version `v26.3.1` (22.09.2025)
* Added env.KC_DB_URL_PORT to JDBC_PING2 (KEYCLOAK-69)

## Version `v26.3.0` (09.09.2025)
* Updated to Keycloak 26.3.3
* Updated FOLIO Keycloak plugin to 26.3.0
* Implement migration script for enabling lightweight access tokens (KEYCLOAK-66)
* Changed JDBC_PING to v2

## Version `v26.2.2` (03.09.2025)
* Changed JDBC_PING to v2

## Version `v26.2.1` (10.06.2025)
* Downgrade admin-fine-grained-authz from v2 to v1 (KEYCLOAK-60)

## Version `v26.2.0` (05.06.2025)
* Updated to Keycloak 26.2.5 (KEYCLOAK-58)
* Use KC_BOOTSTRAP_ADMIN_PASSWORD, not KEYCLOAK_ADMIN_PASSWORD (KEYCLOAK-53)

## Version `v26.1.3` (14.04.2025)
* Upgraded FOLIO Keycloak plugins fixing Netty CVE-2025-24970 (KEYCLOAK-49)

## Version `v26.1.2` (19.03.2025)
* Updated to Keycloak 26.1.4 fixing Netty CVE (KEYCLOAK-48)

## Version `v26.1.1` (14.03.2025)
* Implement POC to automate deploying custom authentication provider (EUREKA-650)
* Use Java 21 Jenkins build node (KEYCLOAK-46)

## Version `v26.1.0` (31.01.2025)
* Updated to Keycloak 26.1.0 (KEYCLOAK-25)
* Fix issues with keycloak v26.1.0 startup (EUREKA-653)
* Updated FOLIO Keycloak plugin version

## Version `v25.0.13` (07.01.2025)
* Increased cache size for authorization (MODSIDECAR-79)

## Version `v25.0.12` (27.11.2024)
* Username, password fields are required (KEYCLOAK-29)
