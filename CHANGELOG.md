# wink-wordpress-plugin changelog

Changelog of wink-wordpress-plugin.

## [2.1.0] - 2026-12-11

### Features

- Support php 8.6 and fix the failing bamboo build (#15) (1787abd)

### Other changes

- Build the plugin once and publish that package (#13) (b012d04)
- Drop the build agent requirement from the specs (#14) (ed82bb1)


## [2.0.0] - 2026-11-06

### Bug fixes

- :bug: skip no-op release commit so set -e can't abort the release (402bc86)
- Amend git-flow back-merge commit before pushing develop to suppress CI (f0ead42)
- *(deploy)* Make the deploy script executable and fix the svn version check (#9) (b2701c9)
- *(deploy)* Do not publish dev-only files to WordPress.org (#10) (bb619ce)

### Documentation

- Update Tested up to to 7.1 and Requires PHP to 8.0 (#11) (9125b7e)

### Features

- [**breaking**] Support php 8.2-8.5 and wordpress 6.3+, upgrade tooling and block api (#12) (1d4bbde)

### Other changes

- *(release)* Add early conflict detection to releaseToMaster script (301aaa6)
- *(release)* Fix conflict-detection abort when master already merged (8dc76c3)
- :wrench: pin release pulls to --ff-only to prevent rebase-on-release (8317721)
- Switch to trunk-based development and publish releases to WordPress.org from Bamboo (#8) (8f388a4)


## 1.5.1 (2026-03-28)

### Other changes

**Merge branch 'master' into develop**


[d51a3](https://github.com/wink-travel/wink-wordpress-plugin/commit/d51a3adee1e7e48) Bjorn Harvold *2026-03-28 10:42:38*


## 1.5.0 (2026-03-28)

### Features

-  PHP 8 modernization, security hardening, and full unit test suite (#5) ([8c5d1](https://github.com/wink-travel/wink-wordpress-plugin/commit/8c5d1c96f760530) Bjorn Harvold)  

### Other changes

**Add claude GitHub actions 1774694142117 (#6)**

* &quot;Claude PR Assistant workflow&quot; 
* &quot;Claude Code Review workflow&quot; 

[b80e8](https://github.com/wink-travel/wink-wordpress-plugin/commit/b80e8f911fbec8c) Bjorn Harvold *2026-03-28 10:36:18*

**:twisted_rightwards_arrows: doc: merged CHANGELOG.md from master into develop branch**


[90a2c](https://github.com/wink-travel/wink-wordpress-plugin/commit/90a2ce66d10b042) Bjorn Harvold *2024-09-07 04:43:40*

**Merge tag '1.4.20' into develop**

* 1.4.20 1.4.20 

[770c7](https://github.com/wink-travel/wink-wordpress-plugin/commit/770c7b10567f6a8) Bjorn Harvold *2024-09-07 04:43:19*


## v1.4.20 (2024-09-07)

### Other changes

**:memo: doc: Updated CHANGELOG.md...**


[d5988](https://github.com/wink-travel/wink-wordpress-plugin/commit/d5988116ab1fb2a) Bjorn Harvold *2024-09-07 04:43:20*


## 1.4.20 (2024-09-07)

### Other changes

**Merge branch 'release/1.4.20'**


[5ce99](https://github.com/wink-travel/wink-wordpress-plugin/commit/5ce9964f5540373) Bjorn Harvold *2024-09-07 04:43:19*

**:twisted_rightwards_arrows: doc: merged CHANGELOG.md from master into develop branch**


[7928b](https://github.com/wink-travel/wink-wordpress-plugin/commit/7928be4278c2f94) Bjorn Harvold *2024-09-07 04:27:06*

**Merge tag '1.4.19' into develop**

* 1.4.19 1.4.19 

[f4471](https://github.com/wink-travel/wink-wordpress-plugin/commit/f447171c941d095) Bjorn Harvold *2024-09-07 04:26:43*


## v1.4.19 (2024-09-07)

### Other changes

**:memo: doc: Updated CHANGELOG.md...**


[8b436](https://github.com/wink-travel/wink-wordpress-plugin/commit/8b43601ca08fafc) Bjorn Harvold *2024-09-07 04:26:44*


## 1.4.19 (2024-09-07)

### Other changes

**Merge branch 'release/1.4.19'**


[dad49](https://github.com/wink-travel/wink-wordpress-plugin/commit/dad49b549e35a8a) Bjorn Harvold *2024-09-07 04:26:43*

**:twisted_rightwards_arrows: doc: merged CHANGELOG.md from master into develop branch**


[e3324](https://github.com/wink-travel/wink-wordpress-plugin/commit/e33241ec3945581) Bjorn Harvold *2024-08-13 09:06:58*

**Merge tag '1.4.18' into develop**

* 1.4.18 1.4.18 

[ebf56](https://github.com/wink-travel/wink-wordpress-plugin/commit/ebf560d156ab712) Bjorn Harvold *2024-08-13 09:06:35*


## v1.4.18 (2024-08-13)

### Other changes

**:memo: doc: Updated CHANGELOG.md...**


[a7649](https://github.com/wink-travel/wink-wordpress-plugin/commit/a76499f29fda258) Bjorn Harvold *2024-08-13 09:06:36*


## 1.4.18 (2024-08-13)

### Other changes

**Merge branch 'release/1.4.18'**


[09cf1](https://github.com/wink-travel/wink-wordpress-plugin/commit/09cf114f7a6befa) Bjorn Harvold *2024-08-13 09:06:35*

**:twisted_rightwards_arrows: doc: merged CHANGELOG.md from master into develop branch**


[b5cff](https://github.com/wink-travel/wink-wordpress-plugin/commit/b5cffff5b256267) Bjorn Harvold *2024-08-13 08:43:58*

**Merge tag '1.4.17' into develop**

* 1.4.17 1.4.17 

[5def5](https://github.com/wink-travel/wink-wordpress-plugin/commit/5def52eece88b21) Bjorn Harvold *2024-08-13 08:43:38*


## v1.4.17 (2024-08-13)

### Other changes

**:memo: doc: Updated CHANGELOG.md...**


[f7250](https://github.com/wink-travel/wink-wordpress-plugin/commit/f7250a4fcf4f2c4) Bjorn Harvold *2024-08-13 08:43:39*


## 1.4.17 (2024-08-13)

### Other changes

**Merge branch 'release/1.4.17'**


[f09c7](https://github.com/wink-travel/wink-wordpress-plugin/commit/f09c7c190f883ed) Bjorn Harvold *2024-08-13 08:43:38*

**refactor(#3): :fire: removed all references to silent login**


[01e0a](https://github.com/wink-travel/wink-wordpress-plugin/commit/01e0ab536c1c630) Bjorn Harvold *2024-08-13 08:42:29*

**:twisted_rightwards_arrows: doc: merged CHANGELOG.md from master into develop branch**


[87461](https://github.com/wink-travel/wink-wordpress-plugin/commit/8746196bf93b576) Bjorn Harvold *2024-04-02 05:07:53*

**Merge tag '1.4.16' into develop**

* 1.4.16 1.4.16 

[e1f36](https://github.com/wink-travel/wink-wordpress-plugin/commit/e1f36c67ad698f5) Bjorn Harvold *2024-04-02 05:07:34*


## v1.4.16 (2024-04-02)

### Other changes

**:memo: doc: Updated CHANGELOG.md...**


[bd991](https://github.com/wink-travel/wink-wordpress-plugin/commit/bd9918f0da561f7) Bjorn Harvold *2024-04-02 05:07:35*


## 1.4.16 (2024-04-02)

### Other changes

**Merge branch 'release/1.4.16'**


[dcbcf](https://github.com/wink-travel/wink-wordpress-plugin/commit/dcbcf88a1ce9332) Bjorn Harvold *2024-04-02 05:07:34*

**Merge pull request #2 from MB-Jan/develop**

* Wink component element update to use attributes instead of json config 

[cc63b](https://github.com/wink-travel/wink-wordpress-plugin/commit/cc63b86fdb30abd) Bjorn Harvold *2024-04-02 05:06:59*

**Wink component element update to use attributes instead of json config**


[e0912](https://github.com/wink-travel/wink-wordpress-plugin/commit/e091206b2d39aa6) Jan Rohweder *2024-04-02 05:03:39*

**:twisted_rightwards_arrows: doc: merged CHANGELOG.md from master into develop branch**


[6bba4](https://github.com/wink-travel/wink-wordpress-plugin/commit/6bba4fc342c870d) Bjorn Harvold *2024-04-01 01:04:00*

**Merge tag '1.4.15' into develop**

* 1.4.15 1.4.15 

[6ba5c](https://github.com/wink-travel/wink-wordpress-plugin/commit/6ba5c0bdc8ffe6a) Bjorn Harvold *2024-04-01 01:03:43*


## v1.4.15 (2024-04-01)

### Other changes

**:memo: doc: Updated CHANGELOG.md...**


[7d560](https://github.com/wink-travel/wink-wordpress-plugin/commit/7d56000e8c6c88f) Bjorn Harvold *2024-04-01 01:03:44*


## 1.4.15 (2024-04-01)

### Other changes

**Merge branch 'release/1.4.15'**


[d83f9](https://github.com/wink-travel/wink-wordpress-plugin/commit/d83f95544f15c20) Bjorn Harvold *2024-04-01 01:03:43*

**Merge pull request #1 from MB-Jan/develop**

* Updated script tag to avoid loading issues of elements.js 

[261cc](https://github.com/wink-travel/wink-wordpress-plugin/commit/261cc8de59e62f4) Bjorn Harvold *2024-04-01 01:02:52*

**Updated script tag to avoid loading issues of elements.js**


[51ba6](https://github.com/wink-travel/wink-wordpress-plugin/commit/51ba6940484c5ef) Jan Rohweder *2024-03-31 08:23:40*

**:twisted_rightwards_arrows: doc: merged CHANGELOG.md from master into develop branch**


[a3f0a](https://github.com/wink-travel/wink-wordpress-plugin/commit/a3f0ab62c1d6f41) Bjorn Harvold *2024-02-26 07:26:31*

**Merge tag '1.4.14' into develop**

* 1.4.14 1.4.14 

[18ab2](https://github.com/wink-travel/wink-wordpress-plugin/commit/18ab246ff59beac) Bjorn Harvold *2024-02-26 07:26:11*


## v1.4.14 (2024-02-26)

### Other changes

**:memo: doc: Updated CHANGELOG.md...**


[1cdbd](https://github.com/wink-travel/wink-wordpress-plugin/commit/1cdbd04892a391e) Bjorn Harvold *2024-02-26 07:26:12*


## 1.4.14 (2024-02-26)

### Other changes

**Merge branch 'release/1.4.14'**


[85b60](https://github.com/wink-travel/wink-wordpress-plugin/commit/85b60d69f19c54a) Bjorn Harvold *2024-02-26 07:26:11*

**:twisted_rightwards_arrows: doc: merged CHANGELOG.md from master into develop branch**


[2e49a](https://github.com/wink-travel/wink-wordpress-plugin/commit/2e49a26e4c7dc87) Bjorn Harvold *2024-02-26 07:24:03*

**Merge tag '1.4.13' into develop**

* 1.4.13 1.4.13 

[9f4d6](https://github.com/wink-travel/wink-wordpress-plugin/commit/9f4d6d19289076b) Bjorn Harvold *2024-02-26 07:23:41*


## v1.4.13 (2024-02-26)

### Other changes

**:memo: doc: Updated CHANGELOG.md...**


[8e44f](https://github.com/wink-travel/wink-wordpress-plugin/commit/8e44fa7b2fcec2e) Bjorn Harvold *2024-02-26 07:23:41*


## 1.4.13 (2024-02-26)

### Other changes

**Merge branch 'release/1.4.13'**


[2136a](https://github.com/wink-travel/wink-wordpress-plugin/commit/2136a250f64be04) Bjorn Harvold *2024-02-26 07:23:41*

**:twisted_rightwards_arrows: doc: merged CHANGELOG.md from master into develop branch**


[6ef02](https://github.com/wink-travel/wink-wordpress-plugin/commit/6ef02bc1e554e44) Bjorn Harvold *2024-02-26 07:17:37*

**Merge tag '1.4.12' into develop**

* 1.4.12 1.4.12 

[f9425](https://github.com/wink-travel/wink-wordpress-plugin/commit/f94256d39e82a19) Bjorn Harvold *2024-02-26 07:17:16*


## v1.4.12 (2024-02-26)

### Other changes

**:memo: doc: Updated CHANGELOG.md...**


[e0105](https://github.com/wink-travel/wink-wordpress-plugin/commit/e01056a8b81dd0b) Bjorn Harvold *2024-02-26 07:17:17*


## 1.4.12 (2024-02-26)

### Other changes

**Merge branch 'release/1.4.12'**


[45830](https://github.com/wink-travel/wink-wordpress-plugin/commit/45830ea3626e2fb) Bjorn Harvold *2024-02-26 07:17:16*

**:twisted_rightwards_arrows: doc: merged CHANGELOG.md from master into develop branch**


[3d0de](https://github.com/wink-travel/wink-wordpress-plugin/commit/3d0de63318c5333) Bjorn Harvold *2024-02-26 06:16:57*

**Merge tag '1.4.11' into develop**

* 1.4.11 1.4.11 

[1ed25](https://github.com/wink-travel/wink-wordpress-plugin/commit/1ed25e377e339d5) Bjorn Harvold *2024-02-26 06:16:35*


## v1.4.11 (2024-02-26)

### Other changes

**:memo: doc: Updated CHANGELOG.md...**


[6e92a](https://github.com/wink-travel/wink-wordpress-plugin/commit/6e92aae1971ab83) Bjorn Harvold *2024-02-26 06:16:37*


## 1.4.11 (2024-02-26)

### Other changes

**Merge branch 'release/1.4.11'**


[9f399](https://github.com/wink-travel/wink-wordpress-plugin/commit/9f39963939f2e90) Bjorn Harvold *2024-02-26 06:16:35*

**:twisted_rightwards_arrows: doc: merged CHANGELOG.md from master into develop branch**


[780ba](https://github.com/wink-travel/wink-wordpress-plugin/commit/780ba78cd59953e) Bjorn Harvold *2024-02-26 06:12:14*

**Merge tag '1.4.10' into develop**

* 1.4.10 1.4.10 

[a81c2](https://github.com/wink-travel/wink-wordpress-plugin/commit/a81c270954d6444) Bjorn Harvold *2024-02-26 06:11:54*


## 1.4.10 (2024-02-26)

### Other changes

**:memo: doc: Updated CHANGELOG.md...**


[b2386](https://github.com/wink-travel/wink-wordpress-plugin/commit/b2386084f841398) Bjorn Harvold *2024-02-26 06:11:55*

**Merge branch 'release/1.4.10'**


[c8a67](https://github.com/wink-travel/wink-wordpress-plugin/commit/c8a6783b996d855) Bjorn Harvold *2024-02-26 06:11:54*

**:twisted_rightwards_arrows: doc: merged CHANGELOG.md from master into develop branch**


[5b94a](https://github.com/wink-travel/wink-wordpress-plugin/commit/5b94a1d656674af) Bjorn Harvold *2024-02-26 06:00:57*

**Merge tag '1.4.9' into develop**

* 1.4.9 1.4.9 

[f920b](https://github.com/wink-travel/wink-wordpress-plugin/commit/f920bb637612841) Bjorn Harvold *2024-02-26 06:00:38*


## 1.4.9 (2024-02-26)

### Other changes

**:memo: doc: Updated CHANGELOG.md...**


[2e032](https://github.com/wink-travel/wink-wordpress-plugin/commit/2e0323cc7bfc784) Bjorn Harvold *2024-02-26 06:00:39*

**Merge branch 'release/1.4.9'**


[476aa](https://github.com/wink-travel/wink-wordpress-plugin/commit/476aa31071930ce) Bjorn Harvold *2024-02-26 06:00:38*

**:twisted_rightwards_arrows: doc: merged CHANGELOG.md from master into develop branch**


[aa65d](https://github.com/wink-travel/wink-wordpress-plugin/commit/aa65dde60a606ec) Bjorn Harvold *2024-02-26 05:58:29*

**Merge tag '1.4.8' into develop**

* 1.4.8 1.4.8 

[28312](https://github.com/wink-travel/wink-wordpress-plugin/commit/283129b62dd82f0) Bjorn Harvold *2024-02-26 05:58:10*


## 1.4.8 (2024-02-26)

### Other changes

**Merge branch 'release/1.4.8'**


[e60fb](https://github.com/wink-travel/wink-wordpress-plugin/commit/e60fb8cfcf2d84b) Bjorn Harvold *2024-02-26 05:58:10*

**:memo: doc: Updated CHANGELOG.md...**


[79771](https://github.com/wink-travel/wink-wordpress-plugin/commit/797719750b1d1a9) Bjorn Harvold *2024-02-26 05:58:10*

**:twisted_rightwards_arrows: doc: merged CHANGELOG.md from master into develop branch**


[c3502](https://github.com/wink-travel/wink-wordpress-plugin/commit/c35026cbe8ff21d) Bjorn Harvold *2024-02-21 04:07:00*

**Merge tag '1.4.7' into develop**

* 1.4.7 1.4.7 

[07d14](https://github.com/wink-travel/wink-wordpress-plugin/commit/07d14c51ccb3538) Bjorn Harvold *2024-02-21 04:06:44*


## 1.4.7 (2024-02-21)

### Other changes

**:memo: doc: Updated CHANGELOG.md...**


[16106](https://github.com/wink-travel/wink-wordpress-plugin/commit/16106ef540b6c2a) Bjorn Harvold *2024-02-21 04:06:45*

**Merge branch 'release/1.4.7'**


[b9fd4](https://github.com/wink-travel/wink-wordpress-plugin/commit/b9fd4f0f33be0ba) Bjorn Harvold *2024-02-21 04:06:44*

**:twisted_rightwards_arrows: doc: merged CHANGELOG.md from master into develop branch**


[49bbf](https://github.com/wink-travel/wink-wordpress-plugin/commit/49bbfeb9a0c311f) Bjorn Harvold *2024-02-15 08:28:50*

**Merge tag '1.4.6' into develop**

* 1.4.6 1.4.6 

[a0d93](https://github.com/wink-travel/wink-wordpress-plugin/commit/a0d93fcdc2701fb) Bjorn Harvold *2024-02-15 08:28:28*


## 1.4.6 (2024-02-15)

### Other changes

**:memo: doc: Updated CHANGELOG.md...**


[fc5a1](https://github.com/wink-travel/wink-wordpress-plugin/commit/fc5a19e827f9577) Bjorn Harvold *2024-02-15 08:28:29*

**Merge branch 'release/1.4.6'**


[289d7](https://github.com/wink-travel/wink-wordpress-plugin/commit/289d748bbe4e6f0) Bjorn Harvold *2024-02-15 08:28:28*

**:twisted_rightwards_arrows: doc: merged CHANGELOG.md from master into develop branch**


[1ecce](https://github.com/wink-travel/wink-wordpress-plugin/commit/1ecce1621a38051) Bjorn Harvold *2024-02-14 03:59:44*

**Merge tag '1.4.5' into develop**

* 1.4.5 1.4.5 

[03216](https://github.com/wink-travel/wink-wordpress-plugin/commit/03216fcf9b280ea) Bjorn Harvold *2024-02-14 03:59:27*


## 1.4.5 (2024-02-14)

### Other changes

**:memo: doc: Updated CHANGELOG.md...**


[0690e](https://github.com/wink-travel/wink-wordpress-plugin/commit/0690e966b94b8e6) Bjorn Harvold *2024-02-14 03:59:28*

**Merge branch 'release/1.4.5'**


[c0010](https://github.com/wink-travel/wink-wordpress-plugin/commit/c00108595beb4c4) Bjorn Harvold *2024-02-14 03:59:27*

**:twisted_rightwards_arrows: doc: merged CHANGELOG.md from master into develop branch**


[8e00a](https://github.com/wink-travel/wink-wordpress-plugin/commit/8e00ae23aac0fad) Bjorn Harvold *2024-02-12 03:22:05*

**Merge tag '1.4.4' into develop**

* 1.4.4 1.4.4 

[60b8d](https://github.com/wink-travel/wink-wordpress-plugin/commit/60b8d6d68b1a42b) Bjorn Harvold *2024-02-12 03:21:49*


## 1.4.4 (2024-02-12)

### Other changes

**:memo: doc: Updated CHANGELOG.md...**


[aaa4a](https://github.com/wink-travel/wink-wordpress-plugin/commit/aaa4ad8e8927821) Bjorn Harvold *2024-02-12 03:21:50*

**Merge branch 'release/1.4.4'**


[b7384](https://github.com/wink-travel/wink-wordpress-plugin/commit/b7384c57649bff7) Bjorn Harvold *2024-02-12 03:21:49*

**:twisted_rightwards_arrows: doc: merged CHANGELOG.md from master into develop branch**


[2415d](https://github.com/wink-travel/wink-wordpress-plugin/commit/2415d165c8e7d1c) Bjorn Harvold *2024-01-31 05:05:24*

**Merge tag '1.4.3' into develop**

* 1.4.3 1.4.3 

[20b69](https://github.com/wink-travel/wink-wordpress-plugin/commit/20b69e008185268) Bjorn Harvold *2024-01-31 05:05:07*


## 1.4.3 (2024-01-31)

### Other changes

**:memo: doc: Updated CHANGELOG.md...**


[d622d](https://github.com/wink-travel/wink-wordpress-plugin/commit/d622d82e49c82b8) Bjorn Harvold *2024-01-31 05:05:08*

**Merge branch 'release/1.4.3'**


[b376f](https://github.com/wink-travel/wink-wordpress-plugin/commit/b376fb4715c9948) Bjorn Harvold *2024-01-31 05:05:07*

**:twisted_rightwards_arrows: doc: merged CHANGELOG.md from master into develop branch**


[dc8a1](https://github.com/wink-travel/wink-wordpress-plugin/commit/dc8a11535a9ad6f) Bjorn Harvold *2024-01-19 05:40:00*

**Merge tag '1.4.2' into develop**

* 1.4.2 1.4.2 

[2eaea](https://github.com/wink-travel/wink-wordpress-plugin/commit/2eaeab626523609) Bjorn Harvold *2024-01-19 05:39:43*


## 1.4.2 (2024-01-19)

### Other changes

**:memo: doc: Updated CHANGELOG.md...**


[8b3b3](https://github.com/wink-travel/wink-wordpress-plugin/commit/8b3b34ee2cb1e22) Bjorn Harvold *2024-01-19 05:39:44*

**Merge branch 'release/1.4.2'**


[9c379](https://github.com/wink-travel/wink-wordpress-plugin/commit/9c37913f55e775a) Bjorn Harvold *2024-01-19 05:39:43*

**:twisted_rightwards_arrows: doc: merged CHANGELOG.md from master into develop branch**


[4fd8e](https://github.com/wink-travel/wink-wordpress-plugin/commit/4fd8e764b1b900d) Bjorn Harvold *2024-01-19 05:35:54*

**Merge tag '1.4.1' into develop**

* 1.4.1 1.4.1 

[0bcdc](https://github.com/wink-travel/wink-wordpress-plugin/commit/0bcdc75688c3acf) Bjorn Harvold *2024-01-19 05:35:37*


## 1.4.1 (2024-01-19)

### Other changes

**:memo: doc: Updated CHANGELOG.md...**


[91f38](https://github.com/wink-travel/wink-wordpress-plugin/commit/91f383489a1cc94) Bjorn Harvold *2024-01-19 05:35:38*

**Merge branch 'release/1.4.1'**


[2b5ea](https://github.com/wink-travel/wink-wordpress-plugin/commit/2b5ea58add2285c) Bjorn Harvold *2024-01-19 05:35:37*

**:twisted_rightwards_arrows: doc: merged CHANGELOG.md from master into develop branch**


[bd6a2](https://github.com/wink-travel/wink-wordpress-plugin/commit/bd6a2f193b0d69d) Bjorn Harvold *2024-01-19 05:28:37*

**:memo: doc: Updated CHANGELOG.md...**


[2e2e6](https://github.com/wink-travel/wink-wordpress-plugin/commit/2e2e66d5bec7b0c) Bjorn Harvold *2024-01-19 05:28:22*

**Merge tag '1.4.0' into develop**

* 1.4.0 1.4.0 

[df8a2](https://github.com/wink-travel/wink-wordpress-plugin/commit/df8a28412238258) Bjorn Harvold *2024-01-19 05:28:21*


## 1.4.0 (2024-01-19)

### Features

-  :memo: update some text and assets ([da774](https://github.com/wink-travel/wink-wordpress-plugin/commit/da7744ed7c04609) Bjorn Harvold)  

### Other changes

**Merge branch 'release/1.4.0'**


[018b3](https://github.com/wink-travel/wink-wordpress-plugin/commit/018b364e37e9b5a) Bjorn Harvold *2024-01-19 05:28:21*

**:twisted_rightwards_arrows: doc: merged CHANGELOG.md from master into develop branch**


[0cba6](https://github.com/wink-travel/wink-wordpress-plugin/commit/0cba6de2a00982a) Bjorn Harvold *2024-01-19 05:21:20*

**:memo: doc: Updated CHANGELOG.md...**


[8921c](https://github.com/wink-travel/wink-wordpress-plugin/commit/8921c14dd14dfc9) Bjorn Harvold *2024-01-19 05:21:03*


## v1.3.1 (2023-09-07)

### Other changes

**:memo: doc: Updated CHANGELOG.md...**


[2469e](https://github.com/wink-travel/wink-wordpress-plugin/commit/2469eb138b51663) Bjorn Harvold *2023-09-07 04:28:31*

**Merge branch 'release/v1.3.1'**


[bc1f2](https://github.com/wink-travel/wink-wordpress-plugin/commit/bc1f2b8e39e2487) Bjorn Harvold *2023-09-07 04:28:30*

**:twisted_rightwards_arrows: doc: merged CHANGELOG.md from master into develop branch**


[6c9ba](https://github.com/wink-travel/wink-wordpress-plugin/commit/6c9ba33295803df) Bjorn Harvold *2023-09-07 04:20:22*

**Merge tag 'v1.3.0' into develop**

* v1.3.0 v1.3.0 

[b698c](https://github.com/wink-travel/wink-wordpress-plugin/commit/b698ccc05cfd4e0) Bjorn Harvold *2023-09-07 04:20:05*


## v1.3.0 (2023-09-07)

### Other changes

**Merge branch 'release/v1.3.0'**


[ea984](https://github.com/wink-travel/wink-wordpress-plugin/commit/ea9846e1aa13fc4) Bjorn Harvold *2023-09-07 04:20:05*

**:memo: doc: Updated CHANGELOG.md...**


[9350c](https://github.com/wink-travel/wink-wordpress-plugin/commit/9350ce8b70f1dc7) Bjorn Harvold *2023-09-07 04:20:05*


## v1.2.23 (2023-06-22)

### Other changes

**:memo: doc: Updated CHANGELOG.md...**


[76b05](https://github.com/wink-travel/wink-wordpress-plugin/commit/76b05ed6421da3d) Bjorn Harvold *2023-06-22 06:54:26*

**Merge branch 'release/v1.2.23'**


[67966](https://github.com/wink-travel/wink-wordpress-plugin/commit/679666fa2d2f323) Bjorn Harvold *2023-06-22 06:54:25*


## v1.2.22 (2023-06-22)

### Other changes

**:memo: doc: Updated CHANGELOG.md...**


[490a5](https://github.com/wink-travel/wink-wordpress-plugin/commit/490a5821452ccd5) Bjorn Harvold *2023-06-22 06:51:45*

**Merge branch 'release/v1.2.22'**


[dbf8a](https://github.com/wink-travel/wink-wordpress-plugin/commit/dbf8a8e66760999) Bjorn Harvold *2023-06-22 06:51:44*


## vv1.2.21 (2023-06-22)

### Other changes

**:memo: doc: Updated CHANGELOG.md...**


[aa985](https://github.com/wink-travel/wink-wordpress-plugin/commit/aa985db31ade66b) Bjorn Harvold *2023-06-22 06:50:43*


## v1.2.21 (2023-06-22)

### Other changes

**Merge branch 'release/v1.2.21'**


[81e51](https://github.com/wink-travel/wink-wordpress-plugin/commit/81e51e722bbcbe0) Bjorn Harvold *2023-06-22 06:50:43*


## v (2023-06-22)

### Other changes

**:memo: doc: Updated CHANGELOG.md...**


[cadf0](https://github.com/wink-travel/wink-wordpress-plugin/commit/cadf0f194ec8d7e) Bjorn Harvold *2023-06-22 06:49:23*


## v1.2.20 (2023-06-22)

### Other changes

**Merge branch 'release/v1.2.20'**


[41cd5](https://github.com/wink-travel/wink-wordpress-plugin/commit/41cd512467c5430) Bjorn Harvold *2023-06-22 06:49:23*

**:wrench: build: updated release script**

* bumped version number 

[d2765](https://github.com/wink-travel/wink-wordpress-plugin/commit/d2765ffd9818c2c) Bjorn Harvold *2023-06-22 06:48:42*

**:wrench: build: updated release script to include a Github release step**


[bc8c2](https://github.com/wink-travel/wink-wordpress-plugin/commit/bc8c2f709f70724) Bjorn Harvold *2023-06-22 06:47:15*


## v1.2.19 (2023-06-22)

### Other changes

**Merge branch 'release/v1.2.19'**


[9f5c2](https://github.com/wink-travel/wink-wordpress-plugin/commit/9f5c23c7cb7df6e) Bjorn Harvold *2023-06-22 06:38:27*

**Updated text**


[e55ac](https://github.com/wink-travel/wink-wordpress-plugin/commit/e55ac6e00ee065f) Bjorn Harvold *2023-06-22 06:37:48*

**:memo: doc: updated readme with correct link**


[c1180](https://github.com/wink-travel/wink-wordpress-plugin/commit/c118015454e25dd) Bjorn Harvold *2022-07-22 07:14:54*


## v1.2.18 (2022-07-22)

### Other changes

**Merge branch 'release/v1.2.18'**


[b65e7](https://github.com/wink-travel/wink-wordpress-plugin/commit/b65e7fa67720024) Bjorn Harvold *2022-07-22 07:10:34*

**Merge pull request #1 from wink-travel/master**

* Merge branch &#x27;release/v1.2.17&#x27; 

[330ed](https://github.com/wink-travel/wink-wordpress-plugin/commit/330eda1bb554630) Bjorn Harvold *2022-07-22 07:07:53*

**Merge branch 'dev-mb' into develop**

* dev-mb: 
* Renamed components to wink 
* Updated Asset URLs 
* Rebranded plugin to WINK 

[8491b](https://github.com/wink-travel/wink-wordpress-plugin/commit/8491b9337ac7c49) Bjorn Harvold *2022-07-21 11:49:33*

**Renamed components to wink**


[914bd](https://github.com/wink-travel/wink-wordpress-plugin/commit/914bd726d9e7e44) Jan Rohweder *2022-07-21 11:07:45*

**Updated Asset URLs**


[c1f3e](https://github.com/wink-travel/wink-wordpress-plugin/commit/c1f3ebbf6d07e0d) Jan Rohweder *2022-07-21 11:01:10*

**Rebranded plugin to WINK**


[f3233](https://github.com/wink-travel/wink-wordpress-plugin/commit/f32333a580ee08c) Jan Rohweder *2022-07-19 15:40:02*


## v1.2.17 (2022-05-19)

### Other changes

**Merge branch 'release/v1.2.17'**


[17a7f](https://github.com/wink-travel/wink-wordpress-plugin/commit/17a7ffc58cdbd51) Bjorn Harvold *2022-05-19 02:33:20*

**Merge branch 'dev-mb' of github.com:iko-travel/iko-travel-affiliate-wordpress-plugin into develop**


[cbe99](https://github.com/wink-travel/wink-wordpress-plugin/commit/cbe994a0a3af10a) Bjorn Harvold *2022-05-19 02:25:23*

**Multiple fixes + New Notice**


[e4b1f](https://github.com/wink-travel/wink-wordpress-plugin/commit/e4b1f7a96832ca5) Jan Rohweder *2022-05-19 02:21:08*


## v1.2.16 (2022-05-16)

### Other changes

**Merge branch 'release/v1.2.16'**


[f9874](https://github.com/wink-travel/wink-wordpress-plugin/commit/f987448cfcc3fa1) Bjorn Harvold *2022-05-16 07:48:37*


## v1.2.15 (2022-05-16)

### Other changes

**Merge branch 'release/v1.2.15'**


[73c25](https://github.com/wink-travel/wink-wordpress-plugin/commit/73c25fac5f82731) Bjorn Harvold *2022-05-16 07:39:08*


## v1.2.14 (2022-05-16)

### Other changes

**Merge branch 'release/v1.2.14'**


[401af](https://github.com/wink-travel/wink-wordpress-plugin/commit/401afb83ec6d246) Bjorn Harvold *2022-05-16 07:27:28*


## v1.2.13 (2022-05-16)

### Other changes

**Merge branch 'release/v1.2.13'**


[f81ab](https://github.com/wink-travel/wink-wordpress-plugin/commit/f81ab0d4eeef19d) Bjorn Harvold *2022-05-16 07:22:52*


## v1.2.12 (2022-05-16)

### Other changes

**Merge branch 'release/v1.2.12'**


[9407a](https://github.com/wink-travel/wink-wordpress-plugin/commit/9407a8a7d69fddd) Bjorn Harvold *2022-05-16 07:17:00*


## v1.2.11 (2022-05-16)

### Bug Fixes

-  **ITW-7**  :bug: fixed local development ([672d3](https://github.com/wink-travel/wink-wordpress-plugin/commit/672d39307206858) Bjorn Harvold)  

### Other changes

**Merge branch 'release/v1.2.11'**


[a8f6d](https://github.com/wink-travel/wink-wordpress-plugin/commit/a8f6db3f41cb83d) Bjorn Harvold *2022-05-16 07:06:50*


## v1.2.10 (2022-05-16)

### Other changes

**Merge branch 'release/v1.2.10'**


[dbb5a](https://github.com/wink-travel/wink-wordpress-plugin/commit/dbb5a95e6f9f488) Bjorn Harvold *2022-05-16 05:18:14*


## v1.2.9 (2022-05-16)

### Other changes

**Merge branch 'release/v1.2.9'**


[d3919](https://github.com/wink-travel/wink-wordpress-plugin/commit/d39196ebc60cabf) Bjorn Harvold *2022-05-16 05:14:47*


## v1.2.8 (2022-05-16)

### Other changes

**Merge branch 'release/v1.2.8'**


[8b387](https://github.com/wink-travel/wink-wordpress-plugin/commit/8b38711d0ff13d6) Bjorn Harvold *2022-05-16 04:50:22*


## v1.2.7 (2022-05-14)

### Other changes

**Merge branch 'release/v1.2.7'**


[e0345](https://github.com/wink-travel/wink-wordpress-plugin/commit/e03457caecbcb6c) Bjorn Harvold *2022-05-14 03:30:10*


## v1.2.6 (2022-05-13)

### Other changes

**Merge branch 'release/v1.2.6'**


[ec51b](https://github.com/wink-travel/wink-wordpress-plugin/commit/ec51b464a7477b4) Bjorn Harvold *2022-05-13 14:16:39*


## v1.2.5 (2022-05-13)

### Features

-  **IWP-3**  :sparkles: more commits ([b9b49](https://github.com/wink-travel/wink-wordpress-plugin/commit/b9b492672a2332a) Bjorn Harvold)  
-  **IWP-3**  :sparkles: added Github action to release to WordPress SVN repo when a branch is tagged ([d431b](https://github.com/wink-travel/wink-wordpress-plugin/commit/d431be1c8057d4e) Bjorn Harvold)  

### Other changes

**Merge branch 'release/v1.2.5'**


[49bdb](https://github.com/wink-travel/wink-wordpress-plugin/commit/49bdb4c318ce217) Bjorn Harvold *2022-05-13 14:09:49*

**Merge branch 'develop' of github.com:iko-travel/iko-travel-affiliate-wordpress-plugin into develop**

* &#x27;develop&#x27; of github.com:iko-travel/iko-travel-affiliate-wordpress-plugin: 
* Adding .idea to repo again 
* Removing .idea from repo 
* Removing .idea from repo 

[cda99](https://github.com/wink-travel/wink-wordpress-plugin/commit/cda99fccf3485e3) Bjorn Harvold *2022-04-22 09:58:21*

**Minor fix for silent-refresh endpoint.**


[f7096](https://github.com/wink-travel/wink-wordpress-plugin/commit/f7096618637cb21) Jan Rohweder *2022-04-20 11:30:02*

**Added further security features.**


[01166](https://github.com/wink-travel/wink-wordpress-plugin/commit/011660f45a53b57) Jan Rohweder *2022-04-20 11:19:26*

**Updated README.txt for WP SVN**


[95c80](https://github.com/wink-travel/wink-wordpress-plugin/commit/95c800bcbf3674d) Jan Rohweder *2022-04-08 10:07:43*

**Updates to add compliance with WordPress codex.**


[3c242](https://github.com/wink-travel/wink-wordpress-plugin/commit/3c2428c7f45a892) Jan Rohweder *2022-04-08 09:31:37*

**Support for silent-refresh.html**


[e80e9](https://github.com/wink-travel/wink-wordpress-plugin/commit/e80e9ca4dcc0a63) Jan Rohweder *2022-02-23 08:31:42*

**Added dynamic version to static resources**


[d3c42](https://github.com/wink-travel/wink-wordpress-plugin/commit/d3c4262250cdeee) Jan Rohweder *2022-02-18 16:09:23*

**Compatibility with new API version.**


[07897](https://github.com/wink-travel/wink-wordpress-plugin/commit/078971d23ce7e2d) Jan Rohweder *2022-02-13 05:12:53*

**Compatibility with new API version.**


[ad788](https://github.com/wink-travel/wink-wordpress-plugin/commit/ad788dbb1ad8a0e) Jan Rohweder *2022-02-13 05:12:10*

**Compatibility with new API version.**


[5024d](https://github.com/wink-travel/wink-wordpress-plugin/commit/5024d5d067650e7) Jan Rohweder *2022-02-13 05:10:59*

**Compatibility with new API version.**


[482ea](https://github.com/wink-travel/wink-wordpress-plugin/commit/482ea54ee3a0e1a) Jan Rohweder *2022-02-13 05:09:39*

**Small Improvements to Content Element**


[91186](https://github.com/wink-travel/wink-wordpress-plugin/commit/91186d0fcee5c83) Jan Rohweder *2022-02-09 07:27:30*

**Bug Fixes and new features**


[a90b8](https://github.com/wink-travel/wink-wordpress-plugin/commit/a90b897cfbd84b8) Jan Rohweder *2022-02-07 08:36:24*

**Adding .idea to repo again**


[a0cbb](https://github.com/wink-travel/wink-wordpress-plugin/commit/a0cbb186748a303) Bjorn Harvold *2021-08-07 15:09:22*

**Removing .idea from repo**


[073a9](https://github.com/wink-travel/wink-wordpress-plugin/commit/073a9d19eca1353) Bjorn Harvold *2021-08-07 15:08:13*

**Removing .idea from repo**


[900b0](https://github.com/wink-travel/wink-wordpress-plugin/commit/900b008151102a1) Bjorn Harvold *2021-08-07 15:06:49*

**Migrated iko.travel wordpress plugin to public Github repo**


[13e47](https://github.com/wink-travel/wink-wordpress-plugin/commit/13e479373172844) Bjorn Harvold *2021-08-07 14:45:59*


## 1.2.6 (2022-05-13)

### Other changes

**Merge branch 'release/1.2.6'**


[6c324](https://github.com/wink-travel/wink-wordpress-plugin/commit/6c32464bdd91da8) Bjorn Harvold *2022-05-13 14:03:28*


