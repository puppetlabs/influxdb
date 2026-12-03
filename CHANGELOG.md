# Change log

All notable changes to this project will be documented in this file. The format is based on [Keep a Changelog](http://keepachangelog.com/en/1.0.0/) and this project adheres to [Semantic Versioning](http://semver.org).

## [v4.0.0](https://github.com/puppetlabs/influxdb/compare/v3.0.1...v4.0.0) (2026-12-02)

### Breaking Changes

- Drop support for CentOS 7, Scientific Linux 7, Ubuntu 18.04 and 20.04, and SLES 12 by @MartyEwings in https://github.com/puppetlabs/influxdb/pull/130

### Added

- Declare support for AlmaLinux 9 and Debian 12 by @MartyEwings in https://github.com/puppetlabs/influxdb/pull/130
- Allow puppetlabs/stdlib 10.x by @imaqsood in https://github.com/puppetlabs/influxdb/pull/132
- Allow puppet/archive 9.x by @bastelfreak in https://github.com/puppetlabs/influxdb/pull/133

### Fixed

- (PUPSUP-200) Fix the initial setup password sensitivity warning without attempting to update existing passwords ([#134](https://github.com/puppetlabs/influxdb/issues/134))
- Update InfluxData's signing key fingerprint by @pebtron in https://github.com/puppetlabs/influxdb/pull/124
- Defer provider host and token file defaults until first use, avoiding Facter lookups at module load by @actowery in https://github.com/puppetlabs/influxdb/pull/129

## [v3.0.1](https://github.com/puppetlabs/influxdb/compare/v3.0.0...v3.0.1) (2026-02-05)

### Fixed

- (SUP-6938) update gpg key by @MartyEwings in https://github.com/puppetlabs/influxdb/pull/121


## [v3.0.0](https://github.com/puppetlabs/influxdb/tree/v3.0.0) (2025-12-04)

[Full Changelog](https://github.com/puppetlabs/influxdb/compare/v2.4.0...3.0.0)

### Breaking Changes

- (SUP-6701): Removed Puppet 7 Support by @MartyEwings in https://github.com/puppetlabs/influxdb/pull/116

### Added

- Update to pdk 3 by @m0dular in https://github.com/puppetlabs/influxdb/pull/107
- toml-rb: Update 2.1.1->4.0.0 by @bastelfreak in https://github.com/puppetlabs/influxdb/pull/112

### Fixed

- Fix tokens with named buckets by @m0dular in https://github.com/puppetlabs/influxdb/pull/110
- Fix: metadata dependency on puppet-archive by @marcusdots in https://github.com/puppetlabs/influxdb/pull/115
- (SUP-6701) PDK update and APT module dependancy update by @MartyEwings in https://github.com/puppetlabs/influxdb/pull/118

## [v2.4.0](https://github.com/puppetlabs/influxdb/tree/v2.4.0) (2023-09-25)

[Full Changelog](https://github.com/puppetlabs/influxdb/compare/v2.3.2...v2.4.0)

### Added

- Move parameter defaults from hiera `common.yaml` to `init.pp` [\#104](https://github.com/puppetlabs/influxdb/pull/104) ([kenyon](https://github.com/kenyon))
- Add Debian 11 support [\#103](https://github.com/puppetlabs/influxdb/pull/103) ([kenyon](https://github.com/kenyon))

## [v2.3.2](https://github.com/puppetlabs/influxdb/tree/v2.3.2) (2023-08-07)

[Full Changelog](https://github.com/puppetlabs/influxdb/compare/v2.3.1...v2.3.2)

### Fixed

- \(\#98\) Fix broken HTTP calls [\#99](https://github.com/puppetlabs/influxdb/pull/99) ([bastelfreak](https://github.com/bastelfreak))

## [v2.3.1](https://github.com/puppetlabs/influxdb/tree/v2.3.1) (2023-08-03)

[Full Changelog](https://github.com/puppetlabs/influxdb/compare/v2.3.0...v2.3.1)

### Fixed

- Make use\_system\_store optional in token function [\#95](https://github.com/puppetlabs/influxdb/pull/95) ([m0dular](https://github.com/m0dular))

## [v2.3.0](https://github.com/puppetlabs/influxdb/tree/v2.3.0) (2023-08-02)

[Full Changelog](https://github.com/puppetlabs/influxdb/compare/v2.2.0...v2.3.0)

### Added

- \(SUP-4373-system\_store\) Add CA bundle option [\#93](https://github.com/puppetlabs/influxdb/pull/93) ([m0dular](https://github.com/m0dular))

## [v2.2.0](https://github.com/puppetlabs/influxdb/tree/v2.2.0) (2023-07-25)

[Full Changelog](https://github.com/puppetlabs/influxdb/compare/v2.1.0...v2.2.0)

### Added

- puppet/archive: Allow 7.x [\#91](https://github.com/puppetlabs/influxdb/pull/91) ([bastelfreak](https://github.com/bastelfreak))
- Update Stdlib version to include 9 [\#90](https://github.com/puppetlabs/influxdb/pull/90) ([MartyEwings](https://github.com/MartyEwings))

### Fixed

- Update legacy fqdn fact [\#88](https://github.com/puppetlabs/influxdb/pull/88) ([elainemccloskey](https://github.com/elainemccloskey))

## [v2.1.0](https://github.com/puppetlabs/influxdb/tree/v2.1.0) (2023-05-26)

[Full Changelog](https://github.com/puppetlabs/influxdb/compare/v2.0.0...v2.1.0)

### Added

- Provider updates [\#66](https://github.com/puppetlabs/influxdb/pull/66) ([h0tw1r3](https://github.com/h0tw1r3))

### Fixed

- \(SUP-4274\) Swapped legacy fact fqdn for networking.fqdn [\#84](https://github.com/puppetlabs/influxdb/pull/84) ([MartyEwings](https://github.com/MartyEwings))
- Fix Errno::EACCES typo [\#82](https://github.com/puppetlabs/influxdb/pull/82) ([m0dular](https://github.com/m0dular))
- \(SUP-4215\) Add creates param to archive resource [\#81](https://github.com/puppetlabs/influxdb/pull/81) ([m0dular](https://github.com/m0dular))

## [v2.0.0](https://github.com/puppetlabs/influxdb/tree/v2.0.0) (2023-04-27)

[Full Changelog](https://github.com/puppetlabs/influxdb/compare/v1.6.0...v2.0.0)

### Changed

- \(SUP-3952\) Remove Puppet 6 as a supported platform [\#78](https://github.com/puppetlabs/influxdb/pull/78) ([elainemccloskey](https://github.com/elainemccloskey))

### Added

- \(SUP-4195\) Puppet 8 release prep [\#79](https://github.com/puppetlabs/influxdb/pull/79) ([MartyEwings](https://github.com/MartyEwings))
- toml installation: Support `install_options` [\#77](https://github.com/puppetlabs/influxdb/pull/77) ([bastelfreak](https://github.com/bastelfreak))
- install toml-rb gem inside puppet agent [\#75](https://github.com/puppetlabs/influxdb/pull/75) ([vchepkov](https://github.com/vchepkov))

### Fixed

- \(SUP-3397\) Do not add/remove the admin user [\#74](https://github.com/puppetlabs/influxdb/pull/74) ([m0dular](https://github.com/m0dular))

## [v1.6.0](https://github.com/puppetlabs/influxdb/tree/v1.6.0) (2023-02-14)

[Full Changelog](https://github.com/puppetlabs/influxdb/compare/v1.5.1...v1.6.0)

### Added

- Add default 90 day bucket retention [\#71](https://github.com/puppetlabs/influxdb/pull/71) ([m0dular](https://github.com/m0dular))

## [v1.5.1](https://github.com/puppetlabs/influxdb/tree/v1.5.1) (2023-02-09)

[Full Changelog](https://github.com/puppetlabs/influxdb/compare/v1.5.0...v1.5.1)

### Fixed

- \(SUP-3968\) Support paginated api responses [\#65](https://github.com/puppetlabs/influxdb/pull/65) ([m0dular](https://github.com/m0dular))

## [v1.5.0](https://github.com/puppetlabs/influxdb/tree/v1.5.0) (2023-02-03)

[Full Changelog](https://github.com/puppetlabs/influxdb/compare/v1.4.0...v1.5.0)

### Added

- GPG key changes [\#62](https://github.com/puppetlabs/influxdb/pull/62) ([m0dular](https://github.com/m0dular))
- Permit short hostnames to be used [\#60](https://github.com/puppetlabs/influxdb/pull/60) ([seanmil](https://github.com/seanmil))

### Fixed

- Update influxdb repo key [\#61](https://github.com/puppetlabs/influxdb/pull/61) ([elfranne](https://github.com/elfranne))

## [v1.4.0](https://github.com/puppetlabs/influxdb/tree/v1.4.0) (2022-11-07)

[Full Changelog](https://github.com/puppetlabs/influxdb/compare/v1.3.1...v1.4.0)

### Added

- \(SUP-3704\) Customize influxdb port [\#56](https://github.com/puppetlabs/influxdb/pull/56) ([m0dular](https://github.com/m0dular))

## [v1.3.1](https://github.com/puppetlabs/influxdb/tree/v1.3.1) (2022-10-10)

[Full Changelog](https://github.com/puppetlabs/influxdb/compare/v1.3.0...v1.3.1)

### Fixed

- \(SUP-3705\) Require Apt::Update class on Ubuntu [\#50](https://github.com/puppetlabs/influxdb/pull/50) ([m0dular](https://github.com/m0dular))

## [v1.3.0](https://github.com/puppetlabs/influxdb/tree/v1.3.0) (2022-10-07)

[Full Changelog](https://github.com/puppetlabs/influxdb/compare/v1.2.1...v1.3.0)

### Added

- Helpful fail message for local host req on install [\#46](https://github.com/puppetlabs/influxdb/pull/46) ([zoojar](https://github.com/zoojar))

## [v1.2.1](https://github.com/puppetlabs/influxdb/tree/v1.2.1) (2022-09-29)

[Full Changelog](https://github.com/puppetlabs/influxdb/compare/v1.2.0...v1.2.1)

### Fixed

- \(Sup 3678\) Fix use\_ssl parameter [\#42](https://github.com/puppetlabs/influxdb/pull/42) ([m0dular](https://github.com/m0dular))

## [v1.2.0](https://github.com/puppetlabs/influxdb/tree/v1.2.0) (2022-09-27)

[Full Changelog](https://github.com/puppetlabs/influxdb/compare/v1.1.0...v1.2.0)

### Added

- Add support for installing from repository on Debian/Ubuntu [\#40](https://github.com/puppetlabs/influxdb/pull/40) ([m0dular](https://github.com/m0dular))
- add debian repo support [\#37](https://github.com/puppetlabs/influxdb/pull/37) ([SimonHoenscheid](https://github.com/SimonHoenscheid))
- Add options to set custom influxdb repo. [\#36](https://github.com/puppetlabs/influxdb/pull/36) ([SimonHoenscheid](https://github.com/SimonHoenscheid))

## [v1.1.0](https://github.com/puppetlabs/influxdb/tree/v1.1.0) (2022-08-17)

[Full Changelog](https://github.com/puppetlabs/influxdb/compare/v1.0.0...v1.1.0)

### Added

- \(SUP-3557\) Add spec tests for the main class [\#32](https://github.com/puppetlabs/influxdb/pull/32) ([m0dular](https://github.com/m0dular))
- provide an option to disable installing from source [\#29](https://github.com/puppetlabs/influxdb/pull/29) ([vchepkov](https://github.com/vchepkov))

## [v1.0.0](https://github.com/puppetlabs/influxdb/tree/v1.0.0) (2022-05-02)

[Full Changelog](https://github.com/puppetlabs/influxdb/compare/v0.3.0...v1.0.0)

### Changed

- Fix require on influxdb service [\#25](https://github.com/puppetlabs/influxdb/pull/25) ([m0dular](https://github.com/m0dular))

### Fixed

- Rescue exception in retrieve\_token function [\#24](https://github.com/puppetlabs/influxdb/pull/24) ([m0dular](https://github.com/m0dular))

## [v0.3.0](https://github.com/puppetlabs/influxdb/tree/v0.3.0) (2022-03-11)

[Full Changelog](https://github.com/puppetlabs/influxdb/compare/v0.2.1...v0.3.0)

### Added

- Use token file on disk to fetch tokens [\#17](https://github.com/puppetlabs/influxdb/pull/17) ([m0dular](https://github.com/m0dular))

### Fixed

- Check if token file exists on disk [\#18](https://github.com/puppetlabs/influxdb/pull/18) ([m0dular](https://github.com/m0dular))
- add DSCR to influxdb2 repo  [\#16](https://github.com/puppetlabs/influxdb/pull/16) ([MartyEwings](https://github.com/MartyEwings))

## [v0.2.1](https://github.com/puppetlabs/influxdb/tree/v0.2.1) (2022-03-07)

[Full Changelog](https://github.com/puppetlabs/influxdb/compare/v0.2.0...v0.2.1)

### Fixed

- Check use\_ssl is not nil [\#11](https://github.com/puppetlabs/influxdb/pull/11) ([ryanjbull](https://github.com/ryanjbull))

## [v0.2.0](https://github.com/puppetlabs/influxdb/tree/v0.2.0) (2022-03-01)

[Full Changelog](https://github.com/puppetlabs/influxdb/compare/v0.1.0...v0.2.0)

### Added

- Use a mixin module instead of inheritance [\#7](https://github.com/puppetlabs/influxdb/pull/7) ([m0dular](https://github.com/m0dular))
- Add puppet-strings documentation [\#1](https://github.com/puppetlabs/influxdb/pull/1) ([m0dular](https://github.com/m0dular))

### Fixed

- Fix fqdn in install error message [\#3](https://github.com/puppetlabs/influxdb/pull/3) ([m0dular](https://github.com/m0dular))

## [v0.1.0](https://github.com/puppetlabs/influxdb/tree/v0.1.0) (2021-12-13)

[Full Changelog](https://github.com/puppetlabs/influxdb/compare/v0.0.2...v0.1.0)

## [v0.0.2](https://github.com/puppetlabs/influxdb/tree/v0.0.2) (2021-11-18)

[Full Changelog](https://github.com/puppetlabs/influxdb/compare/v0.0.1...v0.0.2)

## [v0.0.1](https://github.com/puppetlabs/influxdb/tree/v0.0.1) (2021-11-16)

[Full Changelog](https://github.com/puppetlabs/influxdb/compare/ee8ed1c47240e3712966f9e651749528a5235160...v0.0.1)



\* *This Changelog was automatically generated by [github_changelog_generator](https://github.com/github-changelog-generator/github-changelog-generator)*
