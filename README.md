# National Personal Identifiers

Standalone validation libraries and language-neutral specifications for **115 national personal
identifiers** across **15 programming languages** (1,725 packages in all):
national healthcare identifiers, social security and national insurance numbers, tax identification
numbers, national identity card numbers, and passport numbers.

Every implementation of an identifier follows the same specification and produces the exact same
result for every input — verified by differential testing against the Rust reference implementation.

## Design principles

- **Specification first.** Each identifier has a language-neutral specification in
  [`specifications/`](specifications/) with RFC 2119 requirements, step-by-step pseudocode,
  traceability tables, and machine-readable `test-vectors.json`, plus a tailored `spec/index.md`
  inside every language package.
- **Uniform, small API.** Every package provides `validate`, `is_valid`, `compact` (separator
  normalization), and a validated value type (with idiomatic casing per language).
- **Five fixed error kinds.** Every package reports the first rule broken using the same five
  error kinds: `Characters`, `Length`, `Checksum`, `Date`, and `Structure`.
- **Report, never repair.** Separators are normalized; invalid input is never trimmed, padded,
  re-cased, or guessed.
- **Standalone with zero runtime dependencies.** Packages share no code with each other; each
  carries its own error type and its own copy of only the helpers it uses (such as Luhn, Verhoeff,
  or calendar date checks).
- **Published rules only.** Check digits are verified for the 62 schemes with a published,
  verifiable algorithm; the remaining 53 schemes check format and embedded date
  rules only. Rules and worked examples follow the Lily Design System national identifier
  components.
- **Privacy by design.** No package logs, stores, or transmits input, and error messages never echo
  any part of the rejected identifier.

## Repository layout

```text
.
├── <identifier>/
│   ├── README.md                    # Overview and links to all 15 language packages
│   ├── <identifier>-c/              # Standalone C11 package
│   ├── <identifier>-cpp/            # Standalone C++17 header-only package
│   ├── ...                          # One standalone package per language (15 total)
│   └── <identifier>-zig/            # Standalone Zig package
├── specifications/
│   ├── README.md                    # Index of all 115 language-neutral specifications
│   └── <identifier>-with-specifications/
├── generator/                       # Code, spec, test, and README generators and checkers
├── LICENSE.md
└── LICENSES/
```

## Languages

| Language | Directory suffix | Generator | Checker | Differential test |
|---|---|---|---|---|
| C (C11) | `-c` | `python3 -I generator/c/generate_c.py` | `generator/c/check.sh` | `difftest_langs.py --lang c` |
| C++ (C++17) | `-cpp` | `python3 -I generator/cpp/generate_cpp.py` | `generator/cpp/check.sh` | `difftest_langs.py --lang cpp` |
| C# (.NET 8) | `-csharp` | `python3 -I generator/csharp/generate_csharp.py` | `generator/csharp/check.sh` | `difftest_langs.py --lang csharp` |
| Elixir | `-elixir` | `python3 -I generator/elixir/generate_elixir.py` | `generator/elixir/check.sh` | `difftest_langs.py --lang elixir` |
| Go | `-go` | `python3 -I generator/go/generate_go.py` | `generator/go/check.sh` | `difftest_langs.py --lang go` |
| Java | `-java` | `python3 -I generator/java/generate_java.py` | `generator/java/check.sh` | `difftest_langs.py --lang java` |
| JavaScript (ESM) | `-javascript` | `python3 -I generator/javascript/generate_javascript.py` | `generator/javascript/check.sh` | `difftest_langs.py --lang javascript` |
| Kotlin | `-kotlin` | `python3 -I generator/kotlin/generate_kotlin.py` | `generator/kotlin/check.sh` | `difftest_langs.py --lang kotlin` |
| PHP | `-php` | `python3 -I generator/php/generate_php.py` | `generator/php/check.sh` | `difftest_langs.py --lang php` |
| Python | `-python` | `python3 -I generator/python/generate_python.py` | `generator/python/check.sh` | `difftest_langs.py --lang python` |
| Ruby | `-ruby` | `python3 -I generator/ruby/generate_ruby.py` | `generator/ruby/check.sh` | `difftest_langs.py --lang ruby` |
| Rust (reference) | `-rust` | `python3 -I generator/generate.py` | `generator/check_rust.sh` | reference implementation |
| Swift | `-swift` | `python3 -I generator/swift/generate_swift.py` | `generator/swift/check.sh` | `difftest_langs.py --lang swift` |
| TypeScript | `-typescript` | `python3 -I generator/ts/generate_ts.py` | `generator/ts/check.sh` | `difftest.py` |
| Zig | `-zig` | `python3 -I generator/zig/generate_zig.py` | `generator/zig/check.sh` | `difftest_langs.py --lang zig` |

## Working with this repository

All packages, specifications, and navigation READMEs are generated from the definitions in
[`generator/`](generator/). See [`generator/README.md`](generator/README.md) for the full
developer guide.

```sh
# Regenerate all 15 languages, specifications, and READMEs (or specific slugs/def-names)
generator/regenerate_all.sh [slug-or-def-name ...]

# Fast verification: generator tests, specifications, and 15-language differential tests
generator/check_all.sh --fast

# Full verification across all 1,725 packages and 115 specifications
generator/check_all.sh

# Generator invariant tests and targeted per-language checks
python3 -I generator/test_generators.py
generator/check_rust.sh united-states-social-security-number/united-states-social-security-number-rust
generator/go/check.sh */*-go
generator/specifications/check.sh specifications/*-with-specifications

# Sync standalone packages and monorepo README to the Public Projects monorepo
generator/sync-langs-to-monorepo.sh
```

## Identifiers

| Identifier | Country | Name | Validation | Specification |
|---|---|---|---|---|
| [`al-imarat-raqm-al-huwiyah`](al-imarat-raqm-al-huwiyah/) | United Arab Emirates (الإمارات العربية المتحدة (Al-Imārāt Al-ʿArabiyya Al-Muttaḥida)) | Emirates ID Number | check digit | [spec](specifications/al-imarat-raqm-al-huwiyah-with-specifications/spec/index.md) |
| [`al-jazair-al-raqm-al-tarifi-al-watani`](al-jazair-al-raqm-al-tarifi-al-watani/) | Algeria (الجزائر (al-Jazāʾir)) | National Identification Number (NIN) | format and date only | [spec](specifications/al-jazair-al-raqm-al-tarifi-al-watani-with-specifications/spec/index.md) |
| [`al-kuwayt-al-raqm-al-madani`](al-kuwayt-al-raqm-al-madani/) | Kuwait (الكويت (al-Kuwayt)) | Civil ID Number | check digit | [spec](specifications/al-kuwayt-al-raqm-al-madani-with-specifications/spec/index.md) |
| [`al-urdun-al-raqm-al-watani`](al-urdun-al-raqm-al-watani/) | Jordan (الأردن (al-Urdun)) | National Number | format and date only | [spec](specifications/al-urdun-al-raqm-al-watani-with-specifications/spec/index.md) |
| [`alba-community-health-index`](alba-community-health-index/) | Scotland (Alba) | Community Health Index (CHI) Number | check digit | [spec](specifications/alba-community-health-index-with-specifications/spec/index.md) |
| [`angola-bilhete-de-identidade`](angola-bilhete-de-identidade/) | Angola | Identity Card Number (BI) | format and date only | [spec](specifications/angola-bilhete-de-identidade-with-specifications/spec/index.md) |
| [`aotearoa-national-health-index`](aotearoa-national-health-index/) | New Zealand (Aotearoa) | National Health Index (NHI) Number | check digit | [spec](specifications/aotearoa-national-health-index-with-specifications/spec/index.md) |
| [`argentina-codigo-unico-de-identificacion-laboral`](argentina-codigo-unico-de-identificacion-laboral/) | Argentina | Unique Labour Identification Code (CUIL) | check digit | [spec](specifications/argentina-codigo-unico-de-identificacion-laboral-with-specifications/spec/index.md) |
| [`as-saudiyah-raqm-al-huwiyah-al-wataniyah`](as-saudiyah-raqm-al-huwiyah-al-wataniyah/) | Saudi Arabia (المملكة العربية السعودية (Al-Mamlaka Al-ʿArabiyya As-Suʿūdiyya)) | National Identification Number | check digit | [spec](specifications/as-saudiyah-raqm-al-huwiyah-al-wataniyah-with-specifications/spec/index.md) |
| [`australia-individual-healthcare-identifier`](australia-individual-healthcare-identifier/) | Australia | Individual Healthcare Identifier (IHI) | check digit | [spec](specifications/australia-individual-healthcare-identifier-with-specifications/spec/index.md) |
| [`australia-tax-file-number`](australia-tax-file-number/) | Australia | Tax File Number (TFN) | check digit | [spec](specifications/australia-tax-file-number-with-specifications/spec/index.md) |
| [`azerbaycan-ferdi-identifikasiya-nomresi`](azerbaycan-ferdi-identifikasiya-nomresi/) | Azerbaijan (Azərbaycan) | Personal Identification Number (FIN) | format and date only | [spec](specifications/azerbaycan-ferdi-identifikasiya-nomresi-with-specifications/spec/index.md) |
| [`azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi`](azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi/) | Azerbaijan (Azərbaycan) | Taxpayer Identification Number (VOEN) | format and date only | [spec](specifications/azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-with-specifications/spec/index.md) |
| [`bangladesh-national-identity-card`](bangladesh-national-identity-card/) | Bangladesh (বাংলাদেশ (Bāṃlādēśa)) | National Identity Card Number (NID) | format and date only | [spec](specifications/bangladesh-national-identity-card-with-specifications/spec/index.md) |
| [`belgique-numero-de-registre-national`](belgique-numero-de-registre-national/) | Belgium (Belgique / België / Belgien) | National Register Number (NRN) | check digit | [spec](specifications/belgique-numero-de-registre-national-with-specifications/spec/index.md) |
| [`bharat-aadhaar`](bharat-aadhaar/) | India (भारत (Bhārat)) | Aadhaar | check digit | [spec](specifications/bharat-aadhaar-with-specifications/spec/index.md) |
| [`bharat-ayushman-bharat-health-account-number`](bharat-ayushman-bharat-health-account-number/) | India (भारत (Bhārat)) | Ayushman Bharat Health Account (ABHA) Number | format and date only | [spec](specifications/bharat-ayushman-bharat-health-account-number-with-specifications/spec/index.md) |
| [`bharat-permanent-account-number`](bharat-permanent-account-number/) | India (भारत (Bhārat)) | Permanent Account Number (PAN) | format and date only | [spec](specifications/bharat-permanent-account-number-with-specifications/spec/index.md) |
| [`brasil-cartao-nacional-de-saude`](brasil-cartao-nacional-de-saude/) | Brazil (Brasil) | National Health Card (CNS) | check digit | [spec](specifications/brasil-cartao-nacional-de-saude-with-specifications/spec/index.md) |
| [`bulgaria-edinen-grazhdanski-nomer`](bulgaria-edinen-grazhdanski-nomer/) | Bulgaria (България) | Uniform Civil Number (EGN) | check digit | [spec](specifications/bulgaria-edinen-grazhdanski-nomer-with-specifications/spec/index.md) |
| [`canada-social-insurance-number`](canada-social-insurance-number/) | Canada | Social Insurance Number (SIN) | check digit | [spec](specifications/canada-social-insurance-number-with-specifications/spec/index.md) |
| [`cesko-cestovni-pas`](cesko-cestovni-pas/) | Czech Republic (Česko) | Czech Passport Number | format and date only | [spec](specifications/cesko-cestovni-pas-with-specifications/spec/index.md) |
| [`cesko-rodne-cislo`](cesko-rodne-cislo/) | Czech Republic (Česko) | Birth Number / National Identification Number | check digit | [spec](specifications/cesko-rodne-cislo-with-specifications/spec/index.md) |
| [`chile-rol-unico-nacional`](chile-rol-unico-nacional/) | Chile | Unique National Role (RUN) | check digit | [spec](specifications/chile-rol-unico-nacional-with-specifications/spec/index.md) |
| [`colombia-cedula-de-ciudadania`](colombia-cedula-de-ciudadania/) | Colombia | Citizenship Card Number | format and date only | [spec](specifications/colombia-cedula-de-ciudadania-with-specifications/spec/index.md) |
| [`costa-rica-cedula-de-identidad`](costa-rica-cedula-de-identidad/) | Costa Rica | Identity Card Number | format and date only | [spec](specifications/costa-rica-cedula-de-identidad-with-specifications/spec/index.md) |
| [`cymru-rhif-y-gwasanaeth-iechyd-gwladol`](cymru-rhif-y-gwasanaeth-iechyd-gwladol/) | Wales (Cymru) | National Health Service (NHS) Number | check digit | [spec](specifications/cymru-rhif-y-gwasanaeth-iechyd-gwladol-with-specifications/spec/index.md) |
| [`danmark-personnummer`](danmark-personnummer/) | Denmark (Danmark) | Personal Identification Number (CPR) | format and date only | [spec](specifications/danmark-personnummer-with-specifications/spec/index.md) |
| [`deutschland-krankenversichertennummer`](deutschland-krankenversichertennummer/) | Germany (Deutschland) | Health Insurance Number (KVNR) | check digit | [spec](specifications/deutschland-krankenversichertennummer-with-specifications/spec/index.md) |
| [`ecuador-cedula-de-identidad`](ecuador-cedula-de-identidad/) | Ecuador | Identity Card Number | check digit | [spec](specifications/ecuador-cedula-de-identidad-with-specifications/spec/index.md) |
| [`eesti-isikukood`](eesti-isikukood/) | Estonia (Eesti) | Personal Identification Code (IK) | check digit | [spec](specifications/eesti-isikukood-with-specifications/spec/index.md) |
| [`eire-individual-health-identifier`](eire-individual-health-identifier/) | Eire (Éire / Eire) | Individual Health Identifier (IHI) | format and date only | [spec](specifications/eire-individual-health-identifier-with-specifications/spec/index.md) |
| [`ellada-dematerialised-securities-system`](ellada-dematerialised-securities-system/) | Greece (Ελλάδα) | Dematerialised Securities System (DSS) Investor Share Code | format and date only | [spec](specifications/ellada-dematerialised-securities-system-with-specifications/spec/index.md) |
| [`england-national-health-service-number`](england-national-health-service-number/) | England | National Health Service (NHS) Number | check digit | [spec](specifications/england-national-health-service-number-with-specifications/spec/index.md) |
| [`espana-codigo-de-identificacion-fiscal`](espana-codigo-de-identificacion-fiscal/) | Spain (España) | Tax Identification Number | check digit | [spec](specifications/espana-codigo-de-identificacion-fiscal-with-specifications/spec/index.md) |
| [`espana-tarjeta-sanitaria-individual`](espana-tarjeta-sanitaria-individual/) | Spain (España) | Individual Health Card (TSI) | format and date only | [spec](specifications/espana-tarjeta-sanitaria-individual-with-specifications/spec/index.md) |
| [`france-numero-d-identification-au-repertoire`](france-numero-d-identification-au-repertoire/) | France | French Social Security Number (NIR) | check digit | [spec](specifications/france-numero-d-identification-au-repertoire-with-specifications/spec/index.md) |
| [`ghana-card-personal-identification-number`](ghana-card-personal-identification-number/) | Ghana | Ghana Card Personal Identification Number (PIN) | format and date only | [spec](specifications/ghana-card-personal-identification-number-with-specifications/spec/index.md) |
| [`guatemala-codigo-unico-de-identificacion`](guatemala-codigo-unico-de-identificacion/) | Guatemala | Unique Identification Code (CUI) | format and date only | [spec](specifications/guatemala-codigo-unico-de-identificacion-with-specifications/spec/index.md) |
| [`hanguk-jumin-deungnok-beonho`](hanguk-jumin-deungnok-beonho/) | South Korea (한국 (Hanguk)) | Resident Registration Number (RRN) | format and date only | [spec](specifications/hanguk-jumin-deungnok-beonho-with-specifications/spec/index.md) |
| [`hong-kong-identity-card`](hong-kong-identity-card/) | Hong Kong (香港 (Hēunggóng)) | Hong Kong Identity Card Number | check digit | [spec](specifications/hong-kong-identity-card-with-specifications/spec/index.md) |
| [`hrvatska-osobni-identifikacijski-broj`](hrvatska-osobni-identifikacijski-broj/) | Croatia (Hrvatska) | Personal Identification Number (OIB) | check digit | [spec](specifications/hrvatska-osobni-identifikacijski-broj-with-specifications/spec/index.md) |
| [`indonesia-nomor-induk-kependudukan`](indonesia-nomor-induk-kependudukan/) | Indonesia | Population Identification Number (NIK) | format and date only | [spec](specifications/indonesia-nomor-induk-kependudukan-with-specifications/spec/index.md) |
| [`iran-kod-e-melli`](iran-kod-e-melli/) | Iran (ایران (Īrān)) | National Code | check digit | [spec](specifications/iran-kod-e-melli-with-specifications/spec/index.md) |
| [`island-kennitala`](island-kennitala/) | Iceland (Ísland) | Personal Identity Code (Kennitala) | check digit | [spec](specifications/island-kennitala-with-specifications/spec/index.md) |
| [`italia-codice-fiscale`](italia-codice-fiscale/) | Italy (Italia) | Italian Fiscal Code (CF) | check digit | [spec](specifications/italia-codice-fiscale-with-specifications/spec/index.md) |
| [`ityopya-fayda-identification-number`](ityopya-fayda-identification-number/) | Ethiopia (ኢትዮጵያ (Ītyōṗṗyā)) | Fayda Identification Number (FIN) | format and date only | [spec](specifications/ityopya-fayda-identification-number-with-specifications/spec/index.md) |
| [`kenya-kra-personal-identification-number`](kenya-kra-personal-identification-number/) | Kenya | KRA Personal Identification Number (PIN) | format and date only | [spec](specifications/kenya-kra-personal-identification-number-with-specifications/spec/index.md) |
| [`kypros-national-passport-number`](kypros-national-passport-number/) | Kypros (Κύπρος / Kıbrıs) | Kypros Passport Number | format and date only | [spec](specifications/kypros-national-passport-number-with-specifications/spec/index.md) |
| [`kyrgyzstan-zheke-identifikatsiyalyk-nomer`](kyrgyzstan-zheke-identifikatsiyalyk-nomer/) | Kyrgyzstan (Кыргызстан (Kyrgyzstan)) | Personal Identification Number (PIN) | format and date only | [spec](specifications/kyrgyzstan-zheke-identifikatsiyalyk-nomer-with-specifications/spec/index.md) |
| [`latvija-personas-kods`](latvija-personas-kods/) | Latvia (Latvija) | Personal Code | check digit | [spec](specifications/latvija-personas-kods-with-specifications/spec/index.md) |
| [`libya-al-raqm-al-watani`](libya-al-raqm-al-watani/) | Libya (ليبيا (Lībiyā)) | National Number | format and date only | [spec](specifications/libya-al-raqm-al-watani-with-specifications/spec/index.md) |
| [`liechtenstein-national-identity-card-number`](liechtenstein-national-identity-card-number/) | Liechtenstein | National Identity Card Number | format and date only | [spec](specifications/liechtenstein-national-identity-card-number-with-specifications/spec/index.md) |
| [`liechtenstein-passport-number`](liechtenstein-passport-number/) | Liechtenstein | National Passport Number | format and date only | [spec](specifications/liechtenstein-passport-number-with-specifications/spec/index.md) |
| [`lietuva-asmens-kodas`](lietuva-asmens-kodas/) | Lithuania (Lietuva) | Personal Code | check digit | [spec](specifications/lietuva-asmens-kodas-with-specifications/spec/index.md) |
| [`lietuva-pasas`](lietuva-pasas/) | Lithuania (Lietuva) | Lithuanian Passport Number | format and date only | [spec](specifications/lietuva-pasas-with-specifications/spec/index.md) |
| [`luxembourg-matricule`](luxembourg-matricule/) | Luxembourg | National Identification Number (Matricule) | check digit | [spec](specifications/luxembourg-matricule-with-specifications/spec/index.md) |
| [`magyarorszag-taj-szam`](magyarorszag-taj-szam/) | Hungary (Magyarország) | Social Security Identification Sign (TAJ) | check digit | [spec](specifications/magyarorszag-taj-szam-with-specifications/spec/index.md) |
| [`malaysia-kad-pengenalan`](malaysia-kad-pengenalan/) | Malaysia | MyKad Number (NRIC) | format and date only | [spec](specifications/malaysia-kad-pengenalan-with-specifications/spec/index.md) |
| [`malta-national-identification-number`](malta-national-identification-number/) | Malta | National Identification Number | format and date only | [spec](specifications/malta-national-identification-number-with-specifications/spec/index.md) |
| [`malta-passport-number`](malta-passport-number/) | Malta | National Passport Number | format and date only | [spec](specifications/malta-passport-number-with-specifications/spec/index.md) |
| [`mauritius-national-identity-card-number`](mauritius-national-identity-card-number/) | Mauritius (Maurice / Mauritius) | National Identity Card Number | check digit | [spec](specifications/mauritius-national-identity-card-number-with-specifications/spec/index.md) |
| [`mexico-clave-unica-de-registro-de-poblacion`](mexico-clave-unica-de-registro-de-poblacion/) | Mexico (México) | Unique Population Registry Code (CURP) | check digit | [spec](specifications/mexico-clave-unica-de-registro-de-poblacion-with-specifications/spec/index.md) |
| [`misr-al-raqm-al-qawmi`](misr-al-raqm-al-qawmi/) | Egypt (مصر (Miṣr)) | National Number | format and date only | [spec](specifications/misr-al-raqm-al-qawmi-with-specifications/spec/index.md) |
| [`mocambique-numero-unico-de-identificacao-tributaria`](mocambique-numero-unico-de-identificacao-tributaria/) | Mozambique (Moçambique) | Single Tax Identification Number (NUIT) | check digit | [spec](specifications/mocambique-numero-unico-de-identificacao-tributaria-with-specifications/spec/index.md) |
| [`mongol-registriin-dugaar`](mongol-registriin-dugaar/) | Mongolia (Монгол Улс (Mongol Uls)) | Civil Registration Number | format and date only | [spec](specifications/mongol-registriin-dugaar-with-specifications/spec/index.md) |
| [`nederland-burgerservice-nummer`](nederland-burgerservice-nummer/) | Netherlands (Nederland) | Citizen Service Number (BSN) | check digit | [spec](specifications/nederland-burgerservice-nummer-with-specifications/spec/index.md) |
| [`nederland-identiteitskaart-nummer`](nederland-identiteitskaart-nummer/) | Netherlands (Nederland) | National Identity Card Number | format and date only | [spec](specifications/nederland-identiteitskaart-nummer-with-specifications/spec/index.md) |
| [`nederland-paspoort-nummer`](nederland-paspoort-nummer/) | Netherlands (Nederland) | National Passport Number | format and date only | [spec](specifications/nederland-paspoort-nummer-with-specifications/spec/index.md) |
| [`nigeria-national-identification-number`](nigeria-national-identification-number/) | Nigeria | National Identification Number (NIN) | format and date only | [spec](specifications/nigeria-national-identification-number-with-specifications/spec/index.md) |
| [`nihon-kojin-bango`](nihon-kojin-bango/) | Japan (日本 (Nihon)) | Individual Number (My Number) | check digit | [spec](specifications/nihon-kojin-bango-with-specifications/spec/index.md) |
| [`norge-fodselsnummer`](norge-fodselsnummer/) | Norway (Norge) | Birth Number / 11-digit Personal ID | check digit | [spec](specifications/norge-fodselsnummer-with-specifications/spec/index.md) |
| [`osterreich-sozialversicherungsnummer`](osterreich-sozialversicherungsnummer/) | Austria (Österreich) | Social Insurance Number (SVNR) | check digit | [spec](specifications/osterreich-sozialversicherungsnummer-with-specifications/spec/index.md) |
| [`ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami`](ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami/) | Uzbekistan (Oʻzbekiston) | Personal Identification Number of an Individual (PINFL) | format and date only | [spec](specifications/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-with-specifications/spec/index.md) |
| [`pakistan-computerized-national-identity-card`](pakistan-computerized-national-identity-card/) | Pakistan (پاکستان (Pākistān)) | Computerized National Identity Card Number (CNIC) | format and date only | [spec](specifications/pakistan-computerized-national-identity-card-with-specifications/spec/index.md) |
| [`peru-documento-nacional-de-identidad`](peru-documento-nacional-de-identidad/) | Peru (Perú) | National Identity Document (DNI) | check digit | [spec](specifications/peru-documento-nacional-de-identidad-with-specifications/spec/index.md) |
| [`pilipinas-philhealth-identification-number`](pilipinas-philhealth-identification-number/) | Philippines (Pilipinas) | PhilHealth Identification Number (PIN) | format and date only | [spec](specifications/pilipinas-philhealth-identification-number-with-specifications/spec/index.md) |
| [`pilipinas-philsys-card-number`](pilipinas-philsys-card-number/) | Philippines (Pilipinas) | PhilSys Card Number (PCN) | format and date only | [spec](specifications/pilipinas-philsys-card-number-with-specifications/spec/index.md) |
| [`polska-numer-identyfikacji-podatkowej`](polska-numer-identyfikacji-podatkowej/) | Poland (Polska) | Tax Identification Number (NIP) | check digit | [spec](specifications/polska-numer-identyfikacji-podatkowej-with-specifications/spec/index.md) |
| [`polska-pesel`](polska-pesel/) | Poland (Polska) | National Identification Number (PESEL) | check digit | [spec](specifications/polska-pesel-with-specifications/spec/index.md) |
| [`portugal-numero-de-identificacao-fiscal`](portugal-numero-de-identificacao-fiscal/) | Portugal | Tax Identification Number (NIF) | check digit | [spec](specifications/portugal-numero-de-identificacao-fiscal-with-specifications/spec/index.md) |
| [`portugal-passaporte`](portugal-passaporte/) | Portugal | National Passport Number | format and date only | [spec](specifications/portugal-passaporte-with-specifications/spec/index.md) |
| [`prathet-thai-lek-prajam-tua-prachachon`](prathet-thai-lek-prajam-tua-prachachon/) | Thailand (ประเทศไทย (Prathet Thai)) | National Identification Number | check digit | [spec](specifications/prathet-thai-lek-prajam-tua-prachachon-with-specifications/spec/index.md) |
| [`qatar-al-raqm-al-shakhsi`](qatar-al-raqm-al-shakhsi/) | Qatar (قطر (Qaṭar)) | Qatar ID Number (QID) | format and date only | [spec](specifications/qatar-al-raqm-al-shakhsi-with-specifications/spec/index.md) |
| [`qazaqstan-zheke-saikestendiru-nomiri`](qazaqstan-zheke-saikestendiru-nomiri/) | Kazakhstan (Қазақстан (Qazaqstan)) | Individual Identification Number (IIN) | check digit | [spec](specifications/qazaqstan-zheke-saikestendiru-nomiri-with-specifications/spec/index.md) |
| [`republica-dominicana-cedula-de-identidad-y-electoral`](republica-dominicana-cedula-de-identidad-y-electoral/) | Dominican Republic (República Dominicana) | Identity and Electoral Card | format and date only | [spec](specifications/republica-dominicana-cedula-de-identidad-y-electoral-with-specifications/spec/index.md) |
| [`romania-cod-numeric-personal`](romania-cod-numeric-personal/) | Romania (România) | Personal Numerical Code (CNP) | check digit | [spec](specifications/romania-cod-numeric-personal-with-specifications/spec/index.md) |
| [`romania-pasaport`](romania-pasaport/) | Romania (România) | National Passport Number | format and date only | [spec](specifications/romania-pasaport-with-specifications/spec/index.md) |
| [`rossiya-snils`](rossiya-snils/) | Russia (Россия (Rossiya)) | Individual Insurance Account Number (SNILS) | check digit | [spec](specifications/rossiya-snils-with-specifications/spec/index.md) |
| [`sakartvelo-piradi-nomeri`](sakartvelo-piradi-nomeri/) | Georgia (საქართველო (Sakartvelo)) | Personal Number | format and date only | [spec](specifications/sakartvelo-piradi-nomeri-with-specifications/spec/index.md) |
| [`schweiz-ahv-nummer`](schweiz-ahv-nummer/) | Switzerland (Schweiz / Suisse / Svizzera) | Swiss Social Security Number (AHV/AVS Number) | check digit | [spec](specifications/schweiz-ahv-nummer-with-specifications/spec/index.md) |
| [`senegal-carte-d-identite-biometrique-cedeao`](senegal-carte-d-identite-biometrique-cedeao/) | Senegal (Sénégal) | ECOWAS Biometric Identity Card Number | format and date only | [spec](specifications/senegal-carte-d-identite-biometrique-cedeao-with-specifications/spec/index.md) |
| [`senegal-numero-d-identification-national`](senegal-numero-d-identification-national/) | Senegal (Sénégal) | National Identification Number (NIN) | format and date only | [spec](specifications/senegal-numero-d-identification-national-with-specifications/spec/index.md) |
| [`singapore-national-registration-identity-card`](singapore-national-registration-identity-card/) | Singapore | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) | check digit | [spec](specifications/singapore-national-registration-identity-card-with-specifications/spec/index.md) |
| [`slovenija-emso`](slovenija-emso/) | Slovenia (Slovenija) | Unique Master Citizen Number (EMŠO) | check digit | [spec](specifications/slovenija-emso-with-specifications/spec/index.md) |
| [`slovensko-pas`](slovensko-pas/) | Slovakia (Slovensko) | National Passport Number | format and date only | [spec](specifications/slovensko-pas-with-specifications/spec/index.md) |
| [`slovensko-rodne-cislo`](slovensko-rodne-cislo/) | Slovakia (Slovensko) | Birth Number / Personal Number | check digit | [spec](specifications/slovensko-rodne-cislo-with-specifications/spec/index.md) |
| [`south-africa-identity-number`](south-africa-identity-number/) | South Africa | South African Identity Number | check digit | [spec](specifications/south-africa-identity-number-with-specifications/spec/index.md) |
| [`sri-lanka-national-identity-card`](sri-lanka-national-identity-card/) | Sri Lanka (ශ්‍රී ලංකා / இலங்கை (Śrī Laṅkā / Ilaṅkai)) | National Identity Card Number (NIC) | format and date only | [spec](specifications/sri-lanka-national-identity-card-with-specifications/spec/index.md) |
| [`suomi-henkilotunnus`](suomi-henkilotunnus/) | Finland (Suomi) | Personal Identity Code (HETU) | check digit | [spec](specifications/suomi-henkilotunnus-with-specifications/spec/index.md) |
| [`sverige-personnummer`](sverige-personnummer/) | Sweden (Sverige) | Personal Identity Number | check digit | [spec](specifications/sverige-personnummer-with-specifications/spec/index.md) |
| [`taiwan-guomin-shenfenzheng-tongyi-bianhao`](taiwan-guomin-shenfenzheng-tongyi-bianhao/) | Taiwan (臺灣 (Táiwān)) | National Identification Card Number | check digit | [spec](specifications/taiwan-guomin-shenfenzheng-tongyi-bianhao-with-specifications/spec/index.md) |
| [`tuaisceart-eireann-health-and-care-number`](tuaisceart-eireann-health-and-care-number/) | Tuaisceart Eireann (Tuaisceart Eireann / Tuaisceart Éireann) | Health and Care (H&C) Number | check digit | [spec](specifications/tuaisceart-eireann-health-and-care-number-with-specifications/spec/index.md) |
| [`turkiye-tc-kimlik-numarasi`](turkiye-tc-kimlik-numarasi/) | Turkey (Türkiye) | Turkish Republic Identity Number | check digit | [spec](specifications/turkiye-tc-kimlik-numarasi-with-specifications/spec/index.md) |
| [`uganda-national-identification-number`](uganda-national-identification-number/) | Uganda | National Identification Number (NIN) | format and date only | [spec](specifications/uganda-national-identification-number-with-specifications/spec/index.md) |
| [`ukrayina-rnokpp`](ukrayina-rnokpp/) | Ukraine (Україна (Ukrayina)) | Taxpayer Registration Card Number (RNOKPP) | check digit | [spec](specifications/ukrayina-rnokpp-with-specifications/spec/index.md) |
| [`united-kingdom-national-health-service-number`](united-kingdom-national-health-service-number/) | United Kingdom | National Health Service (NHS) Number | check digit | [spec](specifications/united-kingdom-national-health-service-number-with-specifications/spec/index.md) |
| [`united-kingdom-national-insurance-number`](united-kingdom-national-insurance-number/) | United Kingdom | National Insurance Number (NINO) | format and date only | [spec](specifications/united-kingdom-national-insurance-number-with-specifications/spec/index.md) |
| [`united-states-social-security-number`](united-states-social-security-number/) | United States | Social Security Number (SSN) | format and date only | [spec](specifications/united-states-social-security-number-with-specifications/spec/index.md) |
| [`uruguay-cedula-de-identidad`](uruguay-cedula-de-identidad/) | Uruguay | Identity Card Number | check digit | [spec](specifications/uruguay-cedula-de-identidad-with-specifications/spec/index.md) |
| [`viet-nam-can-cuoc-cong-dan`](viet-nam-can-cuoc-cong-dan/) | Viet Nam (Việt Nam) | Citizen Identification Number (CCCD) | format and date only | [spec](specifications/viet-nam-can-cuoc-cong-dan-with-specifications/spec/index.md) |
| [`yisrael-teudat-zehut`](yisrael-teudat-zehut/) | Israel (ישראל (Yisrael)) | Israeli Identity Number | check digit | [spec](specifications/yisrael-teudat-zehut-with-specifications/spec/index.md) |
| [`zambia-national-registration-card-number`](zambia-national-registration-card-number/) | Zambia | National Registration Card (NRC) Number | format and date only | [spec](specifications/zambia-national-registration-card-number-with-specifications/spec/index.md) |
| [`zhongguo-jumin-shenfenzheng-haoma`](zhongguo-jumin-shenfenzheng-haoma/) | China (中国 (Zhongguo)) | Resident Identity Card Number | check digit | [spec](specifications/zhongguo-jumin-shenfenzheng-haoma-with-specifications/spec/index.md) |
| [`zimbabwe-national-registration-number`](zimbabwe-national-registration-number/) | Zimbabwe | National Registration Number | check digit | [spec](specifications/zimbabwe-national-registration-number-with-specifications/spec/index.md) |

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
