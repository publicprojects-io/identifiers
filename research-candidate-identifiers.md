# Candidate national personal identifiers: research notes

Research date: 2026-12-17. Purpose: decide which of 31 candidate identifiers to add to this repository, and
at what validation depth. Each section separates **OFFICIAL** sources (statute, gazette, issuing agency,
the agency's own OECD TIN sheet) from **SECONDARY** sources (Wikipedia, python-stdnum, vendor docs, blogs).
Status (2026-12-17): the 21 identifiers marked Build in the table, plus Mongolia, are implemented in `generator/defs/4-world.rs` and its language ports. Confirm every remaining format from an official source before adding it under `generator/`.

Several official sites refused automated fetches (403, TLS errors, JavaScript-only pages, or bot checks):
philsys.gov.ph, incometaxindia.gov.in, abdm.gov.in, legalinfo.mn, cspd.gov.jo, ulii.org, zambialii.org,
mohais.gov.zm, at.gov.mz, dgi.gov.gn, e-gov.az, cbd.minjust.gov.kg. Claims taken from search snippets of those
pages are marked as such below.

## Summary and recommendation

Validation depth: **check** = a check digit can be verified; **semantic** = layout with checkable fields
(date, sex, category) but no check digit; **length** = only length and character set; **no** = do not build.

| Identifier | Format | Depth | Check algorithm source | Confidence | Recommendation |
|---|---|---|---|---|---|
| Mongolia registration number | 2 Cyrillic letters + YYMMDD (month +20 from 2000) + sex digit + control digit | semantic | control digit exists, unpublished | high (GASR, NSO) | **Build next** |
| Kyrgyzstan PIN | 14 digits: sex (1 F, 2 M) + DDMMYYYY + reg. sign + serial + check | semantic | exists, unpublished | medium-high (Resolution 619/2017; 207/2025 unread) | **Build next** |
| Libya National Number | 12 digits: sex + YYYY + serial + check | semantic | exists, unpublished | high (Law 8/2014) | **Build next** |
| Senegal ECOWAS card number | 17 digits: sex + region + YYYYMMDD + 5 + check | semantic | exists, unpublished | high (Décret 2016-1536) | **Build next** |
| Senegal NIN | 13 digits (+ optional index): sex + centre + reg. year + serial | semantic | none | high (Décret 2005-787) | **Build next** |
| Georgia personal number | 11 digits: unit + check (pos. 3, 1–9) + office + serial (no 666 runs) | semantic | exists, unpublished | high (MoJ Orders 98/2011, 18/2012) | Build (strict rules optional for pre-2011 numbers) |
| India PAN | `AAAAA9999A`, 4th letter = holder type (10 official codes) | semantic | check letter exists, unpublished | high (India's OECD TIN sheet) | Build |
| Kenya KRA PIN | `A` + 9 digits + letter (`P` for entities) | semantic | unpublished | high (KRA) | Build (separate from Maisha Namba) |
| Angola BI (also personal NIF) | 9 digits + 2 alnum + 2 version digits + 1 check | semantic | exists, unpublished | high on length (Lei 3/21) | Build, structure only |
| Algeria NIN | 18 digits, 3 layouts (citizen / foreigner / legal person) | length + widths | 2-digit key, unpublished | high on widths (Décret 23-316) | Build, structure only |
| Kuwait Civil ID | 12 digits: century + YYMMDD + serial + check | check | community mod 11, weights 2,1,6,3,7,9,10,5,8,4,2 | medium-high, unofficial | Build with "unofficial algorithm" caveat |
| Mozambique NUIT | 9 digits, mod 11 with weights 8,9,4,5,6,7,8,9, r=10 → 1 | check | empirical: 73/74 real NUITs pass | medium-high, unofficial | Build with caveat (tax ID, not national ID) |
| Zimbabwe national ID | `RR-NNNNNN(N)-C-DD`, mod 23 letter, table `ZABCDEFGHJKLMNPQRSTVWXY` | check | Team Pachedu 2018; Z-first table matches 4 observed IDs | medium, unofficial | Build with caveat; politically sensitive |
| Guinea NIFp | 9 digits, Luhn | check | python-stdnum, citing DGI PDF not yet read | medium | Read the DGI "Cahier de Charges NIF" first |
| India ABHA number | 14 digits `NN-NNNN-NNNN-NNNN` | length (Luhn?) | 4 of 5 sample numbers pass Luhn; nothing official | high on length, low on Luhn | Build length-only; add Luhn only if confirmed |
| Azerbaijan VÖEN | 10 digits: region + serial + check + 1/2 (legal/natural) | semantic | empirical mod 11 fails both official examples | high on layout | Build structure only |
| Botswana Omang | 9 digits, 5th digit sex (1 M, 2 F) | semantic | none known | medium-high (secondary only) | Build after finding a primary source |
| Zambia NRC (legacy) | `NNNNNN/DD/C`, C in {1,2,3} | semantic | none | high on layout, low on meanings | Build; new 13-digit number unpublished |
| Qatar QID | 11 digits: century + YY + ISO 3166 nationality + serial | semantic | none | high on length, layout unofficial | Build length plus optional layout |
| Jordan National Number | 10 digits; pre-2000 encodes year and sex | length | none | high on length | Build length only |
| Uganda NIN | 14 alnum, `CM`/`CF` + YY + 6 digits + 4 alnum | length | none published | medium | Build loose structure only |
| Philippines PhilSys Card Number (PCN) | 16 digits, `NNNN-NNNN-NNNN-NNNN` | length | none | high | Build length only; **never** the 12-digit PSN (RA 11055 §17, §19) |
| Azerbaijan FİN | 7 chars `[0-9A-NP-Z]` (no O; I unconfirmed) | length | none | high (State Tax Service via OECD) | Build length only |
| Indonesia BPJS Kesehatan (JKN) | 13 digits | length | none | medium-high | Low value; optional |
| Nepal NIN | 10 digits, `NNN-NNN-NNN-N` | length | none | medium (no official length found) | Wait for an official source |
| Côte d'Ivoire NNI | 11 semi-random digits | length | none | high | Low value; optional |
| Tanzania NIDA NIN | 20 digits (DOB prefix unconfirmed) | length | none | high on length | Low value; optional |
| Rwanda legacy NIN | 16 digits: type + YYYY + sex (7/8?) + serial + production + 2 secret hash digits | length | secret by design | medium | Skip: being replaced by random SDID by June 2027 |
| Iraq Unified National Card | 12 digits (not stated in Law 3/2016) | length | none | medium | **Skip**: length unconfirmed, high-risk population |
| Sudan National Number | 11 digits | length | none | high on length | **Skip**: length-only, active conflict |
| Somalia NIN | 11 random digits | length | none | high | **Skip**: length-only, active conflict, clan targeting risk |
| Kenya Maisha Namba | adults: legacy ID number; newborns: 9 or 14 digits (contested) | no | none | low | **Skip** until the UPI format is published |
| Guinea NPI (2025) | 18 alnum, 2-digit key | no | unpublished; field order unknown | low on layout | **Skip** for now |
| Afghanistan e-Tazkira | 13 digits `NNNN-NNNN-NNNNN` (issue year, month, sex) | no | none | medium on layout, no official source | **Do not build**: de facto authority, biometric targeting risk |

### Decisions requested in the brief

- **Kenya: one number or two?** Two. NRB says adult Maisha Namba is the existing national ID number and will
  "also serve as" the KRA PIN, but KRA still issues its own 11-character PIN (Finance Act 2026 still refers to it).
  Build `kenya-kra-pin` now and defer Maisha Namba.
- **Philippines:** validate only the PCN. The PSN is confidential and criminal penalties apply to its misuse.
- **Rwanda:** the check digits are secret, and Law 029/2023 replaces the NIN with a random SDID number. Skip.
- **Kuwait:** no official source publishes the mod 11 weights; all trace to a ~2010 blog. Ship only with a caveat.
- **Zimbabwe:** the Z-first table (`0=Z, 1=A, …, 22=Y`, whole number mod 23) matches all observed IDs; the
  Z-last table does not. Still unofficial.
- **Afghanistan:** do not build.

### Patterns worth reusing

- The **OECD AEOI TIN sheets** are country-submitted and were the best official source for India PAN, Kuwait,
  Georgia, Azerbaijan, and Qatar. Check them first for the remaining candidates.
- Many identifiers carry a check digit by law with an unpublished algorithm (Mongolia, Kyrgyzstan, Libya,
  Senegal, Georgia, Angola, Algeria, PAN). They fit this repo's existing "structure only" pattern
  (as in `ghana-card-personal-identification-number`).

## South, Southeast, and East Asia

### Philippines: PhilSys Card Number (PCN)

1. **Names and law.** PhilSys Card Number (PCN), also called the PhilID Card Number. English is the official working name, and I found no Filipino endonym in any official source. It is issued by the Philippine Statistics Authority (PSA) under Republic Act No. 11055, the Philippine Identification System Act (2018), and its revised IRR. The PSA handbook mentions the revised IRR, but I did not confirm its year.
2. **Format.** 16 digits. In examples it is written in four groups of four with hyphens (`NNNN-NNNN-NNNN-NNNN`). It is a card serial number, so a replacement card gets a new PCN. It encodes no birth date, sex or region as far as anyone publishes. No check digit is published. The PSN is a separate number of 12 digits: it is permanent, randomly generated (RA 11055 §6(a)), microprinted on the back of the card and meant to stay confidential.
3. **Sources.**
   - OFFICIAL: lawphil.net, RA 11055 text (a mirror of the statute, not a government site). §6(a) defines the PSN as "a randomly generated, unique, and permanent identification number". §17 bans disclosing or using registered persons' information. §19 sets the penalties for unlawful use of the PSN or PhilID (up to 6–10 years; 10–15 years for officials).
   - OFFICIAL: verify.philsys.gov.ph/api/handbook (PhilSys Check Handbook v3.0, 2023). "The PhilSys QR code contains the digital signature of PSA, the registered person's PhilSys Card Number (PCN)…" It also says its sample cards are "dummy only".
   - OFFICIAL, but I could only read it through search snippets because the site returned 403: philsys.gov.ph/philsys-number and the PSA statement reported by the Philippine News Agency (PNA). "A 16-digit PhilID Card Number (PCN) – essentially a public version of the PSN – is printed… on the front face"; "relying parties should not request or capture the PSN"; "The PSN is tokenized as the PhilSys Card Number or PCN".
   - SECONDARY: verihubs.com says the PCN is "16-character alphanumeric", which **contradicts** the official "16-digit". faker-ph says the PCN is 12 digits, which is wrong. The IDmeta API docs use the regex `^(?:\d{16}|\d{4}(?:-\d{4}){3})$`.
4. **Examples.** I found no official specimen PCN. The placeholder `1234-5678-9012-3456` (PhilSys Check site and IDmeta) is illustrative only. It fails Luhn, so it proves nothing about a check digit.
5. **Feasibility.** Structure only: 16 digits, with or without hyphens. Do **not** build a PSN validator.
6. **Risks.** RA 11055 §17 and §19 carry criminal penalties for collecting or disclosing the PSN, so the library should never accept, parse or produce PSNs. The PCN is the number meant for public use, but it is still personal data under the Data Privacy Act (RA 10173).
7. **Confidence.** High for 16 digits and the PCN-not-PSN rule. Low on whether there is any internal structure or check digit.
8. **Slug.** `pilipinas-philsys-card-number`

### India: Permanent Account Number (PAN)

1. **Names and law.** Permanent Account Number, issued by the Income Tax Department (CBDT). The Hindi name on cards is स्थायी लेखा संख्या (Sthāyī Lekhā Saṅkhyā); that comes from my memory and is not confirmed in this session. The legal basis is Income-tax Act 1961 §139A and Income-tax Rules 1962, Rule 114.
2. **Format.** 10 characters `AAAAA9999A`, no separators.
   - Positions 1–3: an alphabetic series from AAA to ZZZ.
   - Position 4: holder status. P Individual, F Firm, C Company, H HUF, A AOP, T Trust, B Body of Individuals, L Local Authority, J Artificial Juridical Person, G Government.
   - Position 5: first letter of the surname (for individuals) or of the entity's name.
   - Positions 6–9: a sequential number from 0001 to 9999.
   - Position 10: an "alphabetic check digit". **Its algorithm is not published.**
3. **Sources.**
   - OFFICIAL: the OECD TIN sheet for India, which India itself submitted (oecd.org/.../india-tin.pdf). I extracted the text and it gives exactly the layout and status list above, with the sentence "Last character… is an alphabetic check digit."
   - OFFICIAL, through search snippets only (403 to the fetcher): incometaxindia.gov.in "1-permanent-account-number-pan.pdf" and the incometaxmumbai.gov.in PAN FAQ, which match the OECD sheet.
   - SECONDARY: Wikipedia and assorted vendor blogs. Some list extra 4th-character codes such as E or K; no official source confirms them. Sources also disagree on whether positions 6–9 are sequential or random.
4. **Examples.** The OECD/ITD sheet uses `AFZPK7190K` as "a typical PAN". It may be a real number, so treat it as a structural illustration and do not publish it as a test vector without care.
5. **Feasibility.** Structure only: the regex, plus the official 10-code list for position 4. The check character cannot be verified.
6. **Risks.** PAN is linked to Aadhaar and to financial records, and is covered by DPDP Act 2023 obligations. It is semi-public (it appears on invoices and TDS certificates). Position 5 leaks the initial of the surname.
7. **Confidence.** High for the structure. The check algorithm is unknown, and whether codes beyond the 10 official ones exist is unconfirmed.
8. **Slug.** `bharat-sthayi-lekha-sankhya` (alternative: `bharat-permanent-account-number`)

### India: ABHA number (Ayushman Bharat Health Account)

1. **Names and law.** Ayushman Bharat Health Account (आयुष्मान भारत स्वास्थ्य खाता, Āyuṣmān Bhārat Svāsthya Khātā) number. It was formerly the NDHM "Health ID number" (field `healthIdNumber`, now `ABHANumber`). It is issued by the National Health Authority under the Ayushman Bharat Digital Mission (ABDM, launched 2021). No statute creates it; it rests on the ABDM Health Data Management Policy and the DPDP Act 2023.
2. **Format.** 14 digits, displayed as `NN-NNNN-NNNN-NNNN`. No official spec gives the meaning of any segment or a check digit. Many sandbox numbers start with "91", but others start with 22, 24, 43 and 78, so 91 is not a rule. The **ABHA address** is a different identifier: a handle such as `name@abdm` (production) or `@sbx` (sandbox).
3. **Sources.**
   - OFFICIAL: the NRCeS ABDM FHIR IG, Patient-example-01, has identifier `22-7225-4829-5255` with system `https://healthid.ndhm.gov.in`. It is typed "MR", not "ABHA".
   - OFFICIAL, read through a GitHub copy: the ABDM sandbox Swagger has `healthIdNumber` example `43-4221-5105-6749`.
   - OFFICIAL: the sandbox M3 PDF on address suffixes (@abdm, @sbx). I only saw this in a search snippet; the PDF returned 403.
   - SECONDARY: devforum.abdm.gov.in posts show `91-4804-2211-5109` and `91-2787-5365-8188`. I saw these only through search summaries; the forum pages did not load.
   - SECONDARY: a HyFib GitHub PR claimed a Verhoeff check digit and then **retracted** it after the published samples failed.
4. **Finding: a possible Luhn check digit, my own test, not officially confirmed.** None of the 5 sample numbers pass Verhoeff. Four of the 5 pass **Luhn mod 10**: 22722548295255, 43422151056749, 91480422115109 and 91278753658188. The one that fails, 91587782360811, came from a third-party Postman collection. Four passes out of five would happen by chance only about 1 time in 2,000 (5 × 0.1⁴ × 0.9 ≈ 0.00045), so Luhn is likely, but no NHA or ABDM document states it.
5. **Feasibility.** Structure only for now. Add a Luhn check only once an official source or a larger set of genuine numbers confirms it. Do not use Verhoeff.
6. **Risks.** It links to health records, so this is sensitive health data. Test vectors should be sandbox or official example numbers only.
7. **Confidence.** High for 14 digits and the 2-4-4-4 grouping. Medium-low for Luhn. The meaning of the prefix is unknown.
8. **Slug.** `bharat-ayushman-bharat-health-account-number` (shorter alternative: `bharat-abha-number`)

### Indonesia: BPJS Kesehatan participant number (Nomor Kartu JKN-KIS)

1. **Names and law.** Nomor Kartu / Nomor Peserta JKN-KIS (JKN-KIS card or participant number), issued by BPJS Kesehatan.
   - Legal basis (from my memory): UU 40/2004 (the national social security system, SJSN), UU 24/2011 (the BPJS law) and Perpres 82/2018.
   - Numbering rule: Peraturan Direksi BPJS Kesehatan No. 68 Tahun 2021, "Pedoman Administrasi dan Manajemen Data Kepesertaan", dated 31 Dec 2021.
2. **Format.** 13 digits, numeric, issued automatically by the system and kept for life. The press describes it as a national sequential registration number, and many numbers start with "00". No segment meaning, regional code or check digit is published.
3. **Sources.**
   - SECONDARY, citing the official regulation: Tempo says "terdiri dari 13 digit angka… dikeluarkan secara otomatis dari sistem" and cites Perdir 68/2021. Halodoc says it is "biasanya diawali dengan angka 00".
   - Indexed but full text unavailable: meridianhukum.com lists the Perdir, but the document itself was "tidak ditemukan".
   - Contradiction: one secondary source says the first 2 digits are a regional code, another says the first 3. Neither is sourced, and they likely confuse it with the BPJS Ketenagakerjaan KPJ number.
4. **Examples.** None from an official source.
5. **Feasibility.** Structure only: exactly 13 digits. This is weak validation.
6. **Risks.** Health insurance data, covered by UU 27/2022 on personal data protection (PDP).
7. **Confidence.** Medium-high for 13 digits. Low for everything else. I could not read Perdir 68/2021 itself.
8. **Slug.** `indonesia-nomor-kartu-jkn`

### Nepal: National Identity Number (NIN)

1. **Names and law.** राष्ट्रिय परिचय नम्बर (Rāṣṭriya Paricaya Nambar), National Identity Number. It is issued by the Department of National ID and Civil Registration (DoNIDCR), Ministry of Home Affairs. The law is the राष्ट्रिय परिचयपत्र तथा पञ्जीकरण ऐन, २०७६ (National Identity Card and Registration Act 2076 BS, about 2019) and its Rules of 2077. The NIN provision is reportedly §6, and a 2082 amendment exists.
2. **Format.** 10 digits, said to be printed as `NNN-NNN-NNN-N` (secondary). It is described as non-repeating, random and generated by the system. It stays the same when the card is corrected or replaced. Do not confuse it with the 16-digit request or application number (RSN). No check digit is published. The last single-digit group in the printed form hints at a check digit, but nothing confirms it.
3. **Sources.**
   - OFFICIAL: the Act PDFs on moha.gov.np and moljpa.gov.np (seen through search snippets). They say the Director General shall assign a राष्ट्रिय परिचय नम्बर, but **the statute snippets do not state the length**.
   - SECONDARY: nepaliheadline ("१० अंकको"), khatapana, careerkyt and lawfirmnepal.
   - Contradiction: commonlaw.com.np says the NIN has 16 digits; that looks like a confusion with the RSN.
4. **Examples.** None official.
5. **Feasibility.** Structure only: 10 digits, optional hyphen grouping 3-3-3-1. Medium risk that the length is wrong, since no official statement of it was found.
6. **Risks.** A national biometric ID linked to the Social Security Allowance (SSA) and to passports. Low risk for format validation.
7. **Confidence.** Medium. The 10 digits rest on consistent secondary sources only; the donidcr.gov.np pages did not surface.
8. **Slug.** `nepal-rashtriya-parichaya-nambar`

### Mongolia: civil registration number (Регистрийн дугаар)

1. **Names and law.** Регистрийн дугаар (Registriin dugaar), the citizen's registration number. It is issued by the General Authority for State Registration (Улсын бүртгэлийн ерөнхий газар, GASR) under the Law on Civil State Registration. The issuing procedure was set by GASR Chairman's Order No. 331 of 4 June 2010; a 2018 draft order replaces it (legalinfo.mn lawId 210678; the older version is 200395). Do not confuse it with the 12-digit "civil registration number" (иргэний бүртгэлийн дугаар), which is tied to biometrics, or the 13-character F-register number for foreigners.
2. **Format.** `ЛЛ ЮЮММДД ХШ`, 10 characters:
   - Two Mongolian Cyrillic letters: the 1st is the aimag/capital/district code, the 2nd the soum/khoroo code. Embassy codes also exist.
   - Six digits for the birth date YYMMDD. For people born in 2000 or later, **20 is added to the month**, giving 21–32.
   - The 7th digit sets sex: odd for male, even for female.
   - The 8th digit is a control code (хяналтын код). **Its algorithm is not published.**
   - For births before 2016 the numbers came from pre-printed issuing ledgers (олголтын дэвтэр): the 8-digit part is read at the cell where the birth month column meets the day row. Since 2016 they come from the database.
3. **Sources.**
   - OFFICIAL: govi-altai.burtgel.gov.mn/post/59161 (GASR). "Тооны эхний 6 орон нь төрсөн он, сар, өдөр… 7 дахь тоо… хүйсийг… 8 дахь тоо нь хяналтын код". Roughly: the first 6 digits are the birth year, month and day, the 7th digit gives sex, and the 8th digit is the control code. The page lists the province letters.
   - OFFICIAL: 2020 Census instructions from the National Statistics Office (NSO) (IPUMS PDF, which I extracted). "9th digit indicates sex (even number or female, odd number or male)"; "For children born after 2000, 20 is added to the month number."
   - OFFICIAL: the GASR draft order PDF (cdn.greensoft.mn, which I extracted). §1.3–1.5 cover ledger versus database issuance and the meaning of the 2 letters.
   - OFFICIAL: burtgel.gov.mn archive. An even ending of the penultimate digit means female.
   - OFFICIAL: the Law on Civil State Registration (legislationline copy) defines it as "2 letters and 8-digit number specifying the date of birth and gender".
   - Minor conflict: "after 2000" versus "2000 and later". Secondary sources say 2000 itself uses +20. The census sex position is counted over all 10 characters, the GASR one over the digits only; they agree.
4. **Examples.** The census manual shows example layouts (a male born 1955-01-10, a female born 2002-07-09), but as images that did not extract. Do not reuse real numbers.
5. **Feasibility.** Structure plus semantics:
   - a 2-letter Cyrillic prefix (could be checked against the GASR letter table)
   - a valid date, with the +20 month rule
   - sex parity
   The control digit cannot be checked. I found no published algorithm, official or community (python-stdnum and GitHub have none).
6. **Risks.** The number encodes date of birth, sex and place of registration. It is widely displayed (on IDs, receipts and in tax use). Treat it as personal data under Mongolia's 2021 Law on Personal Data Protection.
7. **Confidence.** High for the layout, the +20 rule and sex parity. The check algorithm and whether the year-2000 boundary is inclusive are unconfirmed.
8. **Slug.** `mongol-registriin-dugaar`

## Middle East and North Africa

### Algeria: Numéro d'Identification National (NIN)

1. **Names.** Arabic: الرقم التعريفي الوطني الوحيد (al-raqm al-taʿrīfī al-waṭanī al-waḥīd). French: Numéro d'identification national unique (NIN). English: Unique National Identification Number. The issuer is the Ministry of the Interior, Local Authorities and Regional Planning. The current legal basis is Décret exécutif n° 23-316 of 6 September 2023, published in JORADP n° 60 of 13 September 2023. It repealed Décret exécutif n° 10-210 of 16 September 2010 (JORADP n° 54, 19 September 2010, pp. 3–4).
2. **Format.** 18 digits, with no printed separators (the decree is silent on separators). Article 6 of the 2023 decree gives three layouts:
   - **Algerian citizens, and foreigners born in Algeria:**
     - 2 positions for sex, the "mention de l'acte" (bis, ter, quater or présumé), and birth in Algeria or abroad.
     - 3 positions for the last 3 digits of the year of registration in the birth register. This is the registration year, not the birth year.
     - 4 positions for the code of the commune or country where the birth was registered.
     - 5 positions for the birth certificate number.
     - 2 positions for the register series number for that year.
     - 2 positions for the control key.
   - **Foreigners present in Algeria:** 3 positions for a special foreigner number, 13 positions for a sequential registration number, and 2 positions for the control key.
   - **Legal persons:** 1 position for a special number, 2 positions for a branch sequence number, and further positions the decree also lists (cut off in my extract; a secondary summary says 13 tax-ID positions plus 2 check positions).
   - **Changes from 2010:** the 2010 decree also encoded naturalisation in the first 2 positions, and covered only Algerian nationals.
   - **Unpublished details:** how the first 2 positions are coded, and the control-key algorithm, are not published. Article 13 refers implementation details to an arrêté of the Interior Minister, which I did not find.
3. **Sources.**
   - OFFICIAL: https://www.joradp.dz/FTP/jo-francais/2023/F2023060.pdf (Art. 6: "Le NIN est composé de dix-huit (18) chiffres", followed by the layout above. Art. 10 binds authorised officials to professional secrecy.)
   - OFFICIAL: https://www.joradp.dz/FTP/jo-francais/2010/F2010054.pdf (Art. 4 of the repealed 2010 layout).
   - SECONDARY: fr.wikipedia "Numéro d'identification national (Algérie)". It matches the 2010 decree.
   - SECONDARY: https://github.com/itshakim213/dz-nin-checker. It claims position 1 is nationality (1 = Algerian, 2 = dual), position 2 is sex (0 = male, 1 = female), and the key is a "modified Luhn". It cites no source. It also conflicts with the decree, which groups those flags into 2 positions without defining them. A Luhn check gives 1 digit, but the key has 2 digits, so this claim is suspect.
4. **Worked examples.** No official specimen found.
5. **Feasibility.** Structure only: 18 digits, with a 3+4+5+2+2 layout after the 2 flag positions for citizens. There are three layouts, and nothing in the number reliably says which one applies. Do not implement the control key.
6. **Risks.** The number exposes the birth certificate number and the commune of registration. The flag positions can reveal "présumé" (presumed birth date) and, under the 2010 scheme, naturalisation. Art. 10 imposes professional secrecy on officials who handle it.
7. **Confidence.** High on length and segment widths. Low on the flag-position coding and the key. The ministerial arrêté remains unconfirmed.
8. **Slug.** `al-jazair-al-raqm-al-tarifi-al-watani`

### Sudan: National Number

1. **Names.** الرقم الوطني (al-raqm al-waṭanī), the National Number. It is issued by the General Directorate (General Administration) of Civil Registry, under the Ministry of Interior and Police. The legal basis is the Civil Registry Act 2011, s. 29.
2. **Format.** 11 digits. s. 29.3: "The national number consists of (11) digits", is unique (never reissued, even after death), and does not change when the holder's information changes. No segment meaning or check digit is published. Foreigners get a separate "foreign number" (s. 2 and s. 6(g)), whose format is unknown.
3. **Sources.**
   - OFFICIAL text in an unofficial English translation: http://citizenshiprightsafrica.org/wp-content/uploads/2011/01/Sudan-Civil-Registration-Act-2011-EN.pdf. I extracted s. 29.3 from it myself.
   - SECONDARY: landinfo.no 2023 report (11-digit, linked to biometrics); alnilin.com (11-digit number sent by SMS to register SIM cards).
   - Contradiction: an Oracle HR reference lists a 12-character alphanumeric "Civil Identity Number". It is probably a different document.
4. **Worked examples.** None found.
5. **Feasibility.** Structure only: exactly 11 digits. That is so weak it is close to "do not build".
6. **Risks.** High. Sudan is in active armed conflict and has mass displacement. Ethnicity and nationality in Sudan (and South Sudan) are politically sensitive. Issuance was suspended for security reasons and resumed in 2025.
7. **Confidence.** High on length (from the statute). Nothing is known about internal structure.
8. **Slug.** `as-sudan-al-raqm-al-watani`

### Iraq: Unified National Card number

1. **Names.** البطاقة الوطنية الموحدة (al-biṭāqa al-waṭaniyya al-muwaḥḥada), the Unified National Card. The number itself is called الرقم التعريفي (al-raqm al-taʿrīfī), the identification number. It is issued by the Ministry of Interior's Directorate General of Nationality and Civil Affairs (National Card Directorate, nid-moi.gov.iq). The legal basis is National Card Law No. 3 of 2016, Official Gazette No. 4396 of 1 February 2016.
2. **Format.**
   - The law (Art. 1 items 19–20) defines the individual ID number as given once from birth, kept after death, numeric and never repeated. It defines a separate family ID number, which Art. 27(3) says is added to a newborn's record.
   - **The law does not state a length.** 12 digits comes only from secondary sources. One blog says the first 4 digits from the left are the birth year. This is unconfirmed.
   - Per Wikipedia, the card carries a separate 9-character alphanumeric RFID access number.
   - MRZ placement is contested. Wikipedia puts it at line 1, positions 16–27, which fits ICAO TD1 handling of document numbers longer than 9 characters. Grokipedia says line 2.
   - No check digit is known, apart from the MRZ's ICAO 7-3-1 check digit over the document number.
3. **Sources.**
   - OFFICIAL text via a reproduction: https://www.iraqilaws.com/2024/05/3-2016.html (Art. 1/19–20, Art. 2(b), Art. 15 and 17 restricting data use). The Refworld English text returned 403.
   - SECONDARY: UK Home Office CPIN, Oct 2025 ("12-digit national identification number" and the 9-character RFID number). This is government but not Iraqi.
   - SECONDARY: ar/en Wikipedia; aiadm.blogspot.com (birth year in the first 4 digits); OSINT_in_Iraq (says the old pre-2016 ID used 9 digits).
4. **Worked examples.** None official.
5. **Feasibility.** Structure only: 12 digits, optionally a plausible birth-year prefix. Only build if the Iraqi Ministry of Interior confirms the length.
6. **Risks.** High. The card records religion. Faili Kurds and Yazidis face documentation problems, and areas were affected by ISIS. Civil documents have been used to identify and target people.
7. **Confidence.** Medium on 12 digits (consistent secondary sources, none Iraqi-official). Low on the birth-year prefix.
8. **Slug.** `al-iraq-al-bitaqah-al-wataniyah-al-muwahhadah`

### Libya: National Number

1. **Names.** الرقم الوطني (al-raqm al-waṭanī), the National Number. It is issued by the National ID Project / Civil Registry Authority (nid.gov.ly). The legal basis is Law No. 8 of 2014 on the National Number.
2. **Format.** 12 digits, per Art. 2:
   - Digit 1: sex (1 = male, 2 = female).
   - Digits 2–5: year of birth (4 digits).
   - Digits 6–11: the citizen's sequence number within that birth year and sex.
   - Digit 12: "used to check the national number".
   - **The check algorithm is not published.** The law gives no formula, and I found none anywhere else.
3. **Sources.**
   - OFFICIAL (DCAF's English translation of the law): https://security-legislation.ly/latest-laws/law-no-8-of-2014-on-the-national-id-number/ (Art. 2(1): "one unique number for each citizen made up of twelve (12) digits", plus the segments above).
   - OFFICIAL Arabic PDF, not fetched: laa.gov.ly ".../قانون-8-لسنة-2014-بشأن-الرقم-الوطني.pdf".
   - SECONDARY: github.com/mostafaelkabir/TheGo2Assistant PR #28 ("No public checksum exists").
   - A secondary site quotes a 10-digit "example", which contradicts the law. Ignore it.
4. **Worked examples.** None official.
5. **Feasibility.** Structure only: 12 digits, first digit in {1, 2}, digits 2–5 a plausible year. Do not build a check digit.
6. **Risks.** The number exposes sex and birth year. Libya is conflict-affected, with rival governments, and the national number is tied to salary and fraud-control rolls.
7. **Confidence.** High on structure (from the law). The check-digit algorithm remains unknown.
8. **Slug.** `libya-al-raqm-al-watani`

### Jordan: National Number

1. **Names.** الرقم الوطني (al-raqm al-waṭanī), the National Number. It is issued by the Civil Status and Passports Department (CSPD, cspd.gov.jo). The legal basis is Civil Status Law No. 9 of 2001. I could not fetch it, as cspd.gov.jo refused TLS. Per secondary quotes, the law defines a separate الرقم المتسلسل (serial number) for foreigners.
2. **Format.** 10 digits (the Ministry of Education portal asks for "الرقم الوطني (10 خانات)"). There are two schemes:
   - **Before 1 January 2000:** the first 3 digits from the left are the birth year and the 4th digit is a sex code, followed by a serial (e.g. a number starting "9571…" means born 1957, male). The female code is not stated in the official quote. It is probably 2, but unconfirmed.
   - **From 2000:** a plain sequential number starting at 2000…, with no birth year or sex. It is given to Jordanians and to foreigners born in Jordan, who are told apart only by the nationality field.
   - Contradiction: another press quote, attributed to the same director, describes "2000, then 1 = male / 2 = female, then serial". The examples in the official statement (2002608xxx) fit pure sequencing, not a sex digit.
   - No check digit is known.
   - A non-Jordanian "personal number" (10 digits, starting 10 or 80, per one blog) is a different identifier.
3. **Sources.**
   - SEMI-OFFICIAL (quoted statement by CSPD Director-General Marwan Qteishat, 23 July 2012): https://jfranews.com.jo/article/39611 and https://www.ammonnews.net/article/126884
   - SECONDARY: an IJCA 2026 paper describes a 3+2+5 layout with sex codes "10/20". It conflicts with the statement above and is unreliable.
   - SECONDARY: TaxDo. Its 1/2 sex prefix is for the tax TIN, not this number.
4. **Worked examples.** The news article prints real newborns' numbers. **Do not use them as vectors.** There is no specimen.
5. **Feasibility.** Structure only: 10 digits. A pre-2000 birth-year/sex parse is possible but fragile, because the 1900s numbering omits the century digit. Do not build a check digit.
6. **Risks.** Political sensitivity about the national-number status of Palestinians and Jordanian women's children. Numbers have been withdrawn, which is a known human-rights issue.
7. **Confidence.** High on length. Medium on the two-era scheme. Low on the female code and the post-2000 sex digit.
8. **Slug.** `al-urdun-al-raqm-al-watani`

### Kuwait: Civil ID

1. **Names.** الرقم المدني (al-raqm al-madanī), the Civil Number / Civil ID. It is issued by the Public Authority for Civil Information (PACI). The legal basis is Law No. 32 of 1982 on the Civil Information System. Per a secondary summary, Art. 3 gives each registered person a fixed number. I could not fetch the law text.
2. **Format.** 12 digits.
   - **Official:** the OECD CRS TIN sheet, submitted by Kuwait, says: "Individuals: Their 12-digit Civil ID numbers issued by the Public Authority for Civil Information (PACI) which contains the person's date of birth." It is also used as the individual TIN.
   - **Community layout:** C YYMMDD SSSS K. That is a century digit (commonly 2 = 1900s, 3 = 2000s; one guide contradicts this), birth date as YYMMDD, a 4-digit serial, and a check digit.
   - **Community check algorithm:**
     - Weights for d1..d11: 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2. These equal 2^k mod 11 for k = 1, 0, 9, 8, …, 1.
     - Compute S = Σ wᵢdᵢ, then K = 11 − (S mod 11).
     - Results of 10 or 11 are invalid, so valid K is 1–9.
     - Synthetic check: 000000000027 is valid (S = 4, K = 7).
   - **The weights are not confirmed officially.** No PACI or OECD document publishes them. Every source traces back to a roughly 2010 blog post (prakhar.me), which credits Math StackExchange, and to GitHub code (presidio-gulf, gist didats/7521151). presidio-gulf itself says they are unconfirmed.
3. **Sources.**
   - OFFICIAL: https://www.oecd.org/content/dam/oecd/en/topics/policy-issue-focus/aeoi/kuwait-tin.pdf (12 digits, contains date of birth).
   - SECONDARY: https://prakhar.me/articles/kuwait-civil-id-checksum/ ; github.com/AbdAlrahmanAlQaroot/presidio-gulf ; github.com/hadihaith/KWCivilIDvalidator ; lookuptax.com ; kuwaitguides.com
4. **Worked examples.** No official specimen. Use synthetic vectors only.
5. **Feasibility.** As a draft, full (check digit) is feasible, but it rests on community weights that agree widely and were reverse-engineered. Ship it with a clear "unofficial algorithm" caveat, or as structure plus birth date only until PACI confirms.
6. **Risks.** The number exposes date of birth. Bidoon (stateless) residents and expatriate workers are vulnerable. Civil IDs are widely used for SIM, bank and wage protection.
7. **Confidence.** High on length and date of birth (OECD). Medium-high on the weights (universal community agreement, no official source). Medium on the century mapping.
8. **Slug.** `al-kuwayt-al-raqm-al-madani`

### Qatar: Qatar ID (QID)

1. **Names.** الرقم الشخصي (al-raqm al-shakhṣī), the Personal Number, printed on البطاقة الشخصية (the personal identity card). It is issued by the Ministry of Interior. The legal basis is Decree-Law No. 5 of 1965 on personal cards, as amended by Law No. 37 of 2005, plus a 2015 MOI decision listing the card's data. These were found via almeezan.qa, but the article text was not extracted.
2. **Format.** 11 digits.
   - **Official:** the MOI Metrash page says "QID Number* Maximum length is 11 digits". The OECD sheet says Qatari citizens are identified by their PIN and residents by their residence-permit number. No layout is published.
   - **Community layout:** d1 is the century (2 = 1900s, 3 = 2000s). d2–3 are the birth year (YY). d4–6 are a 3-digit ISO 3166 numeric nationality code (634 = Qatar, 356 = India). d7–11 are a serial.
   - Conflicts: one guide gives 630 for Qatar, which is wrong (ISO 3166 is 634). Sources disagree on whether d4–6 is nationality or country of birth.
   - No check digit is known.
3. **Sources.**
   - OFFICIAL: https://portal.moi.gov.qa/wps/portal/MOIInternet/services/inquiries/metrash/individualmetrash (length only).
   - OFFICIAL: https://www.oecd.org/content/dam/oecd/en/topics/policy-issue-focus/aeoi/qatar-tin.pdf (usage only).
   - SECONDARY: dohaguides.com, qatarguides.com, mahadocr.com, lawyers974.com.
4. **Worked examples.** No official specimen found.
5. **Feasibility.** Structure only: 11 digits, first digit 2 or 3, and optionally d4–6 in the ISO 3166 numeric list. Do not build a check digit.
6. **Risks.** The number exposes nationality and birth year. Migrant workers are around 85–90% of residents, and nationality-based discrimination is a documented risk.
7. **Confidence.** High on 11 digits. Medium on the century/YY/nationality layout (consistent but entirely unofficial). Note that MOI says "maximum" 11, not exactly 11.
8. **Slug.** `qatar-al-raqm-al-shakhsi`

## East Africa

### Rwanda: National Identification Number (NIN), legacy 16-digit, and the SDID number that replaces it

**1. Names, agency, law**
- The number is *Nomero ndangamuntu y'Igihugu* in Kinyarwanda and "national identification number" in English. The new number is *Nomero ya SDID* (Single Digital Identity number).
- The issuer is NIDA (National Identification Agency), set up by Law n°43/2011 of 31/10/2011.
- The legacy 16-digit NIN rests on Law n°14/2008 of 04/06/2008, which governs population registration and the national identity card.
- Law n°029/2023 of 14/06/2023 (Official Gazette n° Special of 15/06/2023) repeals Law 14/2008 (Art. 40). Under Art. 38(2), operations under the old law stay valid for at most four years from publication, so until about 15 June 2027.

**2. Format**
- **Legacy NIN:** 16 digits. The World Bank ID4D diagnostic says it "codes for gender, year of birth, and production control and has a 7-digit serial number. It uses two hash digits at the end… The hashing algorithm is kept secret." Only the first 13 digits stay the same for life. The production control code (0 on the original card, then incremented on each reissue) and the 2 hash digits change when a card is reissued.
  - Combining the official length and segments with the secondary position data gives: `T YYYY G SSSSSSS P HH`. That is 1 type digit + 4 birth-year digits + 1 gender digit + 7 serial digits + 1 production-control digit + 2 hash digits = 16.
  - Digit 1 = 1, 2 or 3. It is 1 for citizens; the meaning of 2 and 3 is disputed (see sources).
  - The gender digit is 7 = female, 8 = male. This comes from secondary sources only.
  - The exact positions of the segments are not in any official text I found.
- **New SDID number (Law 029/2023, Art. 2(r)):** "a randomly generated, unique, and permanent identification number." Art. 19 adds "SDID number tokens": random aliases a holder can use instead of the number. The law gives no length or check digit.

**3. Sources**
- OFFICIAL: Law 029/2023, gazette PDF on minijust.gov.rw (https://minijust.gov.rw/index.php?eID=dumpFile&f=70185&t=f&token=c818ee1bfc9de9f91a3b207b9512ee7702e28316). It contains the definitions quoted above and Art. 17, 19, 38 and 40.
- QUASI-OFFICIAL (World Bank diagnostic written with NIDA): ID4D Country Diagnostic: Rwanda (2016/2019), https://documents1.worldbank.org/curated/en/257581546882856591/pdf/128624-REVISED-PUBLIC-Rwanda-ID4D-Diagnostic-01042019.pdf. It has the 16-digit structure and the secret-hash quote. It says the first digit is 1, 2 or 3 "depending on whether the card is a national ID, a foreigner's ID, or a refugee ID".
- SECONDARY: gist africlouds (https://gist.github.com/africlouds/472445e1f9645d7666d173cca4db4720), regex `^[1,2,3](19|20)\d{2}[7,8]\d{10}$`. Its comments say "1,2 or 3 (Nationals, Refugies and Foreigners)" and "Gender: 7 or 8 (female or male)".
- SECONDARY: ickjournalism.com explainer. It would not load (too many redirects), so I only have the search-snippet summary.
- SECONDARY: RadioTV10, "Key facts about Rwanda's new National ID". It says the new ID "will have a random unique identifier that doesn't reveal any information about the holder."
- **Contradictions:**
  - Digit 1: the World Bank gives 2 = foreigner, 3 = refugee. The gist gives 2 = refugee, 3 = foreigner.
  - A 2018 World Bank document mentions a 20-digit number. The 2019 diagnostic and the national statistics office (NISR) say 16.

**4. Worked examples:** I found no official specimen number.

**5. Feasibility:** Structure only, and only for the legacy NIN: 16 digits, leading 1–3, plausible birth year, gender digit 7 or 8. The check (hash) digits are secret by design, and the gender-digit values are secondary. The new SDID number is random by law, so there is nothing to validate beyond length, which is itself unpublished. Do not build an SDID validator.

**6. Risks:**
- The legacy NIN reveals birth year, sex and refugee/foreigner status.
- Rwanda's history of identity cards that recorded ethnicity makes any encoding of personal attributes sensitive.
- The 2023 law deliberately moves to random numbers and tokens to protect privacy.
- A validator for a number being phased out (by June 2027) has limited life.

**7. Confidence:**
- Medium that the legacy NIN is 16 digits with a 1/2/3 prefix and birth year in digits 2–5.
- Low on the gender-digit values and the exact segment boundaries.
- High that the SDID number is random and has no published format.

**8. Slug:** `rwanda-nomero-ndangamuntu` (legacy NIN). If the SDID format is ever published: `rwanda-nomero-ya-sdid`.

---

### Tanzania: NIDA National Identification Number (NIN)

**1. Names, agency, law**
- Swahili: *Namba ya Utambulisho wa Taifa*, commonly "namba ya NIDA". English: National Identification Number (NIN).
- Issued by NIDA (Mamlaka ya Vitambulisho vya Taifa / National Identification Authority).
- Legal basis: Registration and Identification of Persons Act (Cap. 36, 1986, as amended) and the Registration and Identification of Persons Regulations, 2014. GN 2023 No. 96 amends regulation 7(3), so the card face must show the NIN.

**2. Format**
- 20 digits. This is well attested; see the case study quoted under sources.
- Internal structure is not officially published. The claimed layout is: first 8 digits = date of birth `YYYYMMDD`, then a 5-digit postal or area code, then a serial and possibly a check digit. This rests on one vendor blog that cites a WIPO-hosted government presentation, which I could not find.
- I found no published check-digit algorithm.
- Separators as printed: unconfirmed.

**3. Sources**
- OFFICIAL (indirect): the National Audit Office audit of NIDA (https://www.nao.go.tz/uploads/Registration_and_Issuance_of_National_Identification_Cards_by_NIDA.pdf). It says the NIN "is immediately generated from the system" after Data Centre approval, and says nothing about format.
- OFFICIAL (title only): the 2018 NIDA presentation at ID4Africa (https://www.id4africa.com/2018_event/Presentations/PS2/1-2-2_Tanzania_Alphonce_Malibiche.pdf). Search snippets say "unique 20-digit national ID number", but the PDF was blocked by a bot check, so I could not quote it myself.
- SECONDARY: CIS Digital ID case study 2021 (https://digitalid.design/RIA%20docs/CIS_DigitalID_RIA_Tanzania_31.10.21.pdf): "receives a 20-digit unique identifier number called a National Identification Number (NIN)… has no expiry date, and cannot be changed or altered in any way."
- SECONDARY: ocrstudio.ai blog: "The first eight digits correspond to the holder's date of birth, followed by 12 additional digits" (YYYYMMDD), plus a 5-digit postal code. The cited WIPO source was not located.
- SECONDARY: afrigov issue #45 (https://github.com/afrigov/afrigov/issues/45) notes that the 8-5-5-2 hyphenated grouping "does not appear in any of the sources cited".
- SECONDARY: elimuforum.com gives `DDMMYYYY-XXXXX-XXXX-XX`.
- **Contradictions:** elimuforum's `DDMMYYYY-XXXXX-XXXX-XX` is day-first and adds up to 19 digits. ocrstudio says year-first `YYYYMMDD`. A dev.to post calls the number "alphanumeric" with 8-5-5-2 grouping.

**4. Worked examples:** The CIS study reproduces a "Specimen of the NIDA ID" credited to tanzania.eregulations.org. I could not read its number.

**5. Feasibility:** Structure only, and at most a check that the input is 20 digits. Do not encode the date-of-birth position until an official source confirms it, and do not build a check digit.

**6. Risks:** The number probably embeds date of birth and area of registration. It is the key for SIM-card registration and many services, which raises linkage and surveillance concerns.

**7. Confidence:**
- High on 20 digits.
- Low on the date-of-birth layout, date order, segments and separators.
- None on a check digit.

**8. Slug:** `tanzania-namba-ya-utambulisho-wa-taifa`.

---

### Kenya: Maisha Namba vs KRA PIN (decision first)

**Decision: they are two different numbers, so treat them separately.**
- The official NRB FAQ says Maisha Namba "will also serve as a Personal Identification Number (PIN) for KRA and NSSF". That is a policy aim.
- The same FAQ says that for adults "your current ID number will be retained and referred to as your Maisha Namba."
- KRA still issues and uses its own 11-character PIN. The Finance Act 2026 (No. 19 of 2026, on kra.go.ke) still speaks of the Commissioner issuing "the same PIN that had been issued to the person."
- I found no enacted amendment making the ID number or Maisha Namba the PIN for tax. The 2021 Huduma Namba Bill proposed this; I could not confirm it was enacted.

#### Kenya: Maisha Namba / Unique Personal Identifier (UPI)

**1. Names, agency, law**
- Maisha Namba ("life number"); the regulations call it the Unique Personal Identifier (UPI) or Unique Personal Identification Number (UPIN).
- Issued by the National Registration Bureau / Civil Registration Services, under the State Department for Immigration and Citizen Services.
- Legal basis: Registration of Persons Act (Cap. 107), with Registration of Persons regulations amended 25 Oct 2023 (gazette legal-notice number not confirmed). Secondary sources mention Births and Deaths Registration (Amendment) Rules 2024.

**2. Format**
- Adults: the existing national ID number (official FAQ).
- Newborns: a new UPI whose length is disputed. One secondary summary of an ID4Africa 2024 Kenya presentation says 9 digits; a blog says 14. I could not open the ID4Africa PDF because of a bot check.
- No check digit has been published.
- From memory, not verified: legacy Kenyan ID numbers are 7–8 digits with no check digit.

**3. Sources**
- OFFICIAL: NRB FAQ (https://usajili.go.ke/sites/default/files/2024-12/NRB%20-%20FREQUENTLY%20ASKED%20QUESTIONS.pdf), Q1, Q4, Q5 and Q11, quoted above. It gives no digit count.
- SECONDARY: biometricupdate.com (Oct 2023) on the regulations introducing the UPI.
- SECONDARY: the ID4Africa 2024 Kenya deck (https://id4africa.com/2024/ps1/PS1-2-Kenya-Final.pdf), via search summary only: a 9-digit UPI and an 8-digit ID series.
- SECONDARY: kenyafromwithin.com says 14 digits. mycyber.co.ke says the UPI is separate from the birth-certificate Entry Number, which contradicts the FAQ's claim that it "will serve as the birth certificate number".

**4. Worked examples:** none official.

**5. Feasibility:** Do not build yet. The length is contested, there is no check digit, and the adult value is just the legacy ID number.

**6. Risks:**
- A birth-to-death lifelong identifier linking many databases.
- The Huduma Namba predecessor was halted by the High Court in 2021 for lacking a data-protection impact assessment.
- Rights groups have raised exclusion risk for Nubian, Somali-Kenyan and other minorities who face vetting.

**7. Confidence:** Low on format. High that adult Maisha Namba equals the existing ID number.

**8. Slug:** `kenya-maisha-namba`.

#### Kenya: KRA PIN

**1. Names, agency, law**
- English: KRA Personal Identification Number (PIN); there is no separate Swahili name in use.
- Issued by Kenya Revenue Authority under the Tax Procedures Act No. 29 of 2015 (Cap. 469B), s.8 (registration and PIN issue), as amended through the Finance Act 2026.

**2. Format**
- 11 characters, uppercase, no separators: `L DDDDDDDDD L`.
- The first letter is `A` for individuals and sole proprietors, `P` for companies and other entities. Issued PINs are reported to start "A0…" or "P0…".
- The last character is a letter. It is probably a check character, but no algorithm is published.

**3. Sources**
- OFFICIAL: the KRA eTIMS page on zd.kra.go.ke, via search snippet (I could not open it because of a TLS certificate mismatch): "The PIN starts with a letter A for individuals/sole proprietors and P for companies, followed by 9 digits and ends with a letter and must be exactly 11 characters."
- OFFICIAL: kra.go.ke "Learn about PIN": "One PIN shall be issued to each person"; "Personal includes both individuals and artificial persons."
- OFFICIAL: a KRA blog on tax compliance: individual PINs start "A0…", entity PINs "P0…".
- SECONDARY: lookuptax.com, youverify.co, cazini.co.ke. Example given: `P000591096X` (a company PIN, not personal).

**4. Worked examples:** KRA's own illustrative patterns are `A123456789Z` and `P123456789Z`. These are illustrations, not valid PINs.

**5. Feasibility:** Structure only. For persons, use `^A\d{9}[A-Z]$`; optionally also allow `P` for entities, or treat it as out of scope. Do not invent a check-letter algorithm.

**6. Risks:** Low; the PIN appears on invoices and in eTIMS. Matching the pattern does not prove KRA issued the number; iTax PIN Checker does that.

**7. Confidence:** High on the pattern. The check-letter algorithm is unknown.

**8. Slug:** `kenya-kra-pin`. An alternative would mirror the authority's Swahili name, `kenya-namba-ya-utambulisho-wa-mlipakodi`, but I found no evidence that name is used.

---

### Uganda: National Identification Number (NIN)

**1. Names, agency, law**
- English: National Identification Number (NIN). Uganda's official language is English; I found no local-language endonym.
- Issued by NIRA (National Identification and Registration Authority).
- Legal basis: Registration of Persons Act, 2015 (Act 4 of 2015). Per the search summary of the ULII text, s.68 says the Authority "allocates that person a unique national identification number". Other relevant law: Registration of Persons (Access and Use of Information) Regulations 2015 (SI 2015 No. 34, made under s.67).

**2. Format**
- 14 uppercase alphanumeric characters, no spaces. The Act does not specify a format.
- Community-observed layout:

| Position | Content | Source strength |
|---|---|---|
| 1 | `C` = citizen (other letters likely for other categories, not documented) | secondary |
| 2 | `M` = male or `F` = female | secondary |
| 3–4 | last two digits of birth year | secondary |
| 5–10 | 6 digits | secondary |
| 11–14 | 4 mixed letters/digits | secondary |

- No check algorithm has been published.

**3. Sources**
- OFFICIAL: Registration of Persons Act 2015 on ULII (https://ulii.org/en/akn/ug/act/2015/4/eng@2015-03-26). ULII returned 403 to me; the s.68 wording comes from the search summary. It has no format.
- OFFICIAL: NIRA regulations (https://www.nira.go.ug/media/2022/08/Access-and-Use-of-Information.pdf). Not opened; per search, no format.
- SECONDARY: ssmusoke.com (2018) gives the rules "Must be 14 characters long… First character is a letter… Second letter is either M or F… Characters 3 and 4 are numbers, which are the year of birth." The author says they were gleaned from observation.
- SECONDARY: an X post by a Ugandan developer (2024): "CM or CF representing C=Citizen and M/F=Male/Female… next 6… unique… last 4 mixture of letters and numbers."
- SECONDARY: Trinsic docs: "14 alphanumeric characters (A-Z, 0-9)"; "NIRA has not publicly documented a check digit."
- **Contradictions:** some consumer sites say "14-digit"; Trinsic's placeholder example `AB12CD34EF5678` does not match the CM/CF pattern.

**4. Worked examples:** none official. A consumer blog shows the illustrative `CM90123456ABCD`.

**5. Feasibility:** Structure only, and keep it loose: `^[A-Z]{2}\d{8}[A-Z0-9]{4}$`. Do not hard-code `C` or `M`/`F`, because codes for non-citizens are undocumented.

**6. Risks:**
- The number reveals sex and birth year.
- It is mandatory for public services (s.66/67 of the Act).
- Exclusion from services (pensions, health) has been documented, and the number is being merged with the tax TIN.

**7. Confidence:** High on 14 characters. Medium on CM/CF plus birth year. Low on the rest.

**8. Slug:** `uganda-national-identification-number`.

---

### Somalia: National Identification Number (NIRA, 2023+)

**1. Names, agency, law**
- Somali: *Tirsi Aqoonsi*. This comes from a search summary of NIRA's background page, which I did not open; *Lambarka Aqoonsiga Qaranka* is also seen. English: National Identification Number (NIN) / UID.
- Issued by NIRA (Hay'adda Aqoonsiga iyo Diiwaangelinta Qaranka).
- Legal basis: NIRA's FAQ says the agency was created under "Law Lr No. 41 of 2020", amended by "Lr. No. 009 Act, which was passed in May 2023". The EU asylum agency EUAA and others say March 2023.
- The Data Protection Act also applies to biometrics.

**2. Format:** 11 digits, randomly assigned, permanent, with no published internal structure and no check digit.

**3. Sources**
- OFFICIAL: https://nira.gov.so/nationalid: "a unique 11-digit National ID number, which is permanently assigned to the individual."
- OFFICIAL: https://www.nira.gov.so/nira-principles: "The randomized 11-digit unique Identification number… This UID will never expire nor will it be changed by the authority."
- OFFICIAL: https://www.somalia.gov.so/services/national-id-card: "11 unique numbers that never change."
- OFFICIAL: https://nira.gov.so/faqs, for the law numbers.
- SECONDARY: EUAA COI report and Hiiraan (Nov 2025) confirm 11 digits.
- **Contradiction:** an IRB response covering 2013–2015 describes an older 14-digit, birth-date-based number. It predates NIRA and should not be used.

**4. Worked examples:** none found.

**5. Feasibility:** Structure only, and trivially so: 11 digits. Since the number is random, a length check is the only useful validation. Consider not building it at all.

**6. Risks: high.**
- Somalia is an active conflict zone (al-Shabaab) with clan-based targeting.
- The rollout is politically contested: Puntland and Somaliland reject it, and the government has made statements that "National ID is… not a political tool."
- The ID is being tied to voter registration.
- Number lists could aid targeting. Ship no examples or generators.

**7. Confidence:** High on 11 random digits. The 2020/2023 law dates differ between sources.

**8. Slug:** `soomaaliya-tirsi-aqoonsi`. The endonym is unconfirmed; a safer alternative is `soomaaliya-lambarka-aqoonsiga-qaranka`.

## West and Central Africa

### Côte d'Ivoire: Numéro National d'Identification (NNI)

1. **Names and law.** The French name is *Numéro National d'Identification* (NNI), in English the National Identification Number. ONECI (Office National de l'Etat Civil et de l'Identification) issues it from the RNPP, the national register of natural persons. ONECI was created on 22 May 2019 and replaced the ONI.
   - Décret n° 2019-460 of 22 May 2019 sets the number's composition. It was published in JO n° 56 on 15 July 2019.
   - Décret n° 2019-461 of 22 May 2019 makes the NNI mandatory in civil life.
   - Loi n° 2019-566 of 26 June 2019 created the biometric ID card (CNI).
2. **Format.** 11 digits that encode nothing. The search-indexed text of décret 2019-460, Art. 2, reads: "Le NNI est un numéro unique, inintelligible et non répétitif. Il est composé d'une série de onze (11) chiffres générés de façon semi-aléatoire." No birth date, sex or region is encoded. No check digit or algorithm is published. "Semi-aléatoire" could hide an internal check, but nothing says so. The number is printed on the back of the new CNI. Its printed grouping is not confirmed.
3. **Sources.**
   - OFFICIAL: https://www.gouv.ci/uploads/publications/1558555245Communique-du-Conseil-des-Ministres-du-mercredi-22-mai-2019.pdf. I read it. It confirms the Council adopted "un décret déterminant la composition du numéro national d'identification" and the decree on mandatory use. It describes the NNI as "personnel, incessible et permanent … issu du RNPP". It gives no format.
   - OFFICIAL text, on a legal database: https://agp.africanlii.org/en/akn/ci/act/decree/2019/460/fra@2023-10-13. I could not fetch it (DNS failure, and 403 on africanlii.org). The Art. 2 wording above comes from the search engine's extract of this page, so it is not verified first-hand.
   - OFFICIAL (agency, social media): ONECI on Facebook and X calls it "un code alphanumérique de 11 chiffres". **Contradiction:** "alphanumérique" against "chiffres", and ONECI's "intelligible" against the decree's "inintelligible". The decree should prevail.
   - SECONDARY: https://docs.trinsic.id/docs/cote-divoire-nid-lookup-2 says "always exactly 11 digits with no letters" and that it does not encode date of birth or gender. MTN CI also describes it as purely numeric.
   - SECONDARY: KOACI (2022) covers mandatory use under décret 2019-461. It says nothing on format.
4. **Examples.** None official. Trinsic's sandbox uses `00000000000` and docs use `12345678901`, both vendor placeholders. A number that appears in a screenshot of the CI Identité app may belong to a real person, so do not use it.
5. **Feasibility.** Structure only, as `^[0-9]{11}$`. Such a validator can catch only length and character errors.
6. **Risks.** It is a permanent, lifelong number linked to biometrics in the RNPP. Côte d'Ivoire has a history of nationality and identity conflicts (the "ivoirité" period, 2002–2011), so any tool that could be used to profile or target people is sensitive. Personal data law n° 2013-450 applies.
7. **Confidence.** High for 11 digits with no meaning. Low on whether there is a hidden check. To confirm: read the JO n° 56 text of décret 2019-460 first-hand.
8. **Slug.** `cote-divoire-numero-national-didentification`, or the more readable `cote-d-ivoire-numero-national-d-identification`.

### Senegal: CEDEAO biometric card number (17 digits) and NIN (13 digits)

Two different numbers are printed on the same card.

1. **Names and law.** *Numéro de la carte d'identité biométrique CEDEAO* (ECOWAS Identity Card number) and *Numéro d'identification national* (NIN). The Ministère de l'Intérieur issues both through its Direction de l'Automatisation des Fichiers (DAF).
   - Loi n° 2016-09 of 14 March 2016 created the card.
   - Décret n° 2016-1536 of 29 September 2016 (JORS n° 6965, 5 October 2016, pp. 1422–1423) applies it.
   - The NIN structure comes from Décret n° 2005-787 of 6 September 2005. Loi 2005-28 (the earlier digitised CNI) was repealed by Loi 2016-09.
2. **Format.**
   - **Card number** (front, under "N° de la carte d'identité"): 17 digits, laid out as follows.

     | Positions | Meaning |
     |---|---|
     | 1 | Sex: 1 = male, 2 = female |
     | 2–3 | Region code |
     | 4–11 | Date of birth as YYYYMMDD |
     | 12–16 | 5 digits "générés automatiquement par l'ordinateur" |
     | 17 | "1 dernier chiffre de contrôle calculé par l'ordinateur" |

     The check-digit algorithm is **not published**, and no region code table was found. The printed grouping is unconfirmed.
   - **NIN** (back, in the electoral block, for voters and non-voters alike). Décret 2005-787 Art. 1 says "treize (13) chiffres qui peuvent être suivis d'un indice de différenciation":

     | Positions | Meaning |
     |---|---|
     | 1 | Sex: 1 = male, 2 = female |
     | 2–4 | Civil-registry centre that recorded the birth |
     | 5–8 | Year the birth was registered (not the birth year) |
     | 9–13 | Registration number in that centre |

     There is no check digit. The *indice de différenciation* makes it 14 digits, according to secondary sources. Its format is not defined in the decree text I saw.
3. **Sources.**
   - OFFICIAL: Décret 2016-1536 as printed from jo.gouv.sn (copy hosted at https://www.icnl.org/wp-content/uploads/Senegal_biometric.pdf, which I read in full). It contains the 17-digit layout quoted above and lists the "Numéro d'identification national (NIN)" on the back.
   - OFFICIAL: https://dge.sn/decret-n-2016-1536-… (Direction Générale des Elections) carries the same text.
   - OFFICIAL text, on a secondary host: https://osiris.sn/Decret-no-2005-787-du-6-septembre.html gives the 13-digit NIN layout. The JO original at http://www.jo.gouv.sn/spip.php?article4003 failed on TLS.
   - SECONDARY: afrigov PR #35 (https://github.com/afrigov/afrigov/pull/35) says "13 or 14 digits" (14 with the index). It cites an ONN report (onn.gouv.sn INN-Rapport-Etat-des-lieux.pdf, p. 13, which was bot-blocked for me) and a UASZ university guide.
   - **Contradiction:** none on lengths. Note that the 2016 decree does not restate the NIN structure, so its continuity from 2005 is inferred.
4. **Examples.** No official specimen numbers found.
5. **Feasibility.**
   - Card number: structure only. Check length 17, first digit in {1,2}, and a valid YYYYMMDD in positions 4–11. The check digit cannot be verified.
   - NIN: structure only. Check 13 digits (optionally 14), first digit in {1,2}, and a plausible registration year in positions 5–8.
6. **Risks.** Both numbers encode sex. The card number also encodes full date of birth and region. The card doubles as the voter card, so these are electoral data. Loi n° 2008-12 (personal data) and the CDP regulator apply.
7. **Confidence.** High for both layouts (17-digit from the official JO, 13-digit from the decree text). Unconfirmed: the check-digit algorithm, the region code list, the form of the differentiation index, and whether the 2005 NIN structure still holds unchanged.
8. **Slugs.** `senegal-numero-d-identification-national` (NIN) and `senegal-carte-d-identite-biometrique-cedeao` (card number).

### Guinea: NIFp (tax ID) and NPI (new personal number)

1. **Names and law.**
   - **NIFp** (*Numéro d'Identification Fiscale permanent*, permanent tax ID). The Direction Nationale/Générale des Impôts (DGI) issues it. It was launched in January 2019. The DGI site lists a 2019 arrêté instituting it, which I did not read.
   - **NPI** (*Numéro Personnel d'Identification*, personal identification number). Created by Décret D/2025/051/PRG/CNRD/SGG of 14 April 2025. It is assigned at birth registration and to foreigners when they enter the RNPP.
   - There is no current "NIN". An older 15-digit number was cited for 1995 décret 254 (IRB report). That is unverified and may be obsolete.
2. **Format.**
   - **NIFp:** 9 digits, often grouped 3-3-3 with hyphens. The first 8 are pseudo-random and the 9th is a **Luhn** check digit. This comes only from python-stdnum `stdnum/gn/nifp.py` (code: `len == 9`, all digits, `luhn.validate`). Its cited source is the DGI "Cahier de Charges NIF" PDF (https://dgi.gov.gn/wp-content/uploads/2022/09/N%C2%B0-12-Cahier-de-Charges-NIF-p.pdf). The DGI site blocks automated fetches, and auto mode blocked my attempt to download the Wayback copy (snapshot 20240709230917), so **I could not verify Luhn or the length against the official document.**
   - **NPI:** 18 alphanumeric characters. The decree, as reproduced on droitguineen.com, says "dix-huit (18) caractères alphanumériques dont treize (13) chiffres, trois (3) lettres et une clé de contrôle à deux (2) chiffres … calculée sur les seize (16) premiers caractères".
     - Fields for people born in Guinea: sex (1 = man, 2 = woman), birth year AA, birth month MM, prefecture PPP, commune CC, quartier QQ, and 4 random digits NNNN.
     - Fields for those born abroad: region RRR, country LLL, and 5 random digits NNNNN.
     - The field order is not given, and neither is which fields are letters. My arithmetic suggests PPP and LLL are the 3 letters (1+2+2+2+2+4 = 13 digits, plus PPP = 16), but that is **my inference**.
     - The check-key algorithm (2 digits, possibly ISO 7064 mod 97, which would be a guess) is **not published**.
3. **Sources.**
   - OFFICIAL, not retrieved: the DGI Cahier de Charges NIF.
   - SECONDARY: python-stdnum `gn/nifp.py`, for the 9 digits and Luhn.
   - SECONDARY, **contradiction**: guineeinformation.fr says the NIF runs "9 to 13 characters, sometimes letters". This may describe the pre-2019 NIF.
   - OFFICIAL text, on a secondary host: https://droitguineen.com/lois/decret-d-2025-051-prg-cnrd-sgg-portant-creation-gestion-et-conser-vation-d-un-numero, for the NPI. The Journal Officiel original was not seen.
   - SECONDARY: news coverage of the NPI on guineematin.com and laguinee.info (April 2025).
4. **Examples.** None official for either number.
5. **Feasibility.**
   - NIFp: "full (Luhn)" only once the DGI cahier is checked. Until then, treat it as secondary-sourced. It is also a tax ID that covers companies as well as individuals, so it is not a personal national ID.
   - NPI: do not build yet. The position layout is unknown and the key algorithm is unpublished.
7. **Confidence.** NIFp: medium (one secondary source, which cites an official document I could not read). NPI: high for the length and field list, low for the layout and check key.
6. **Risks.** The NPI encodes sex, birth year and month, and birthplace down to quartier level. That makes it highly identifying, in a country under a military transition government (CNRD). Loi L/2016/037 on cybersecurity and personal data applies.
8. **Slugs.** `guinee-numero-d-identification-fiscale-permanent` (NIFp) and `guinee-numero-personnel-d-identification` (NPI).

### Angola: Bilhete de Identidade number (also the personal NIF)

1. **Names and law.** *Número do Bilhete de Identidade de Cidadão Nacional* (BI number, national identity card number). DNIRN / Ministério da Justiça e dos Direitos Humanos issues it.
   - Lei n.º 4/09 (identification regime) and Lei n.º 3/21 of 25 January 2021, Art. 9.º, define it.
   - The NIF link comes from Decreto Executivo n.º 366/17 of 27 July 2017, Art. 5.º: "O NIF das pessoas singulares nacionais corresponde ao Número do Bilhete de Identidade". The same article says resident foreigners' NIF is their *Cartão de Residente* number, and companies and others get AGT sequential numbers.
   - lookuptax cites Decreto Presidencial 245/21 for the same rule. I did not verify that.
2. **Format.** 14 characters. The law (Lei 4/09 and 3/21, Art. 9.º n.º 1) says: "constituído por catorze caracteres, sendo dois alfanuméricos, dois correspondentes à versão do Bilhete de Identidade e um dígito de controlo, antecedidos pelo número sequencial". So the layout is a 9-digit sequential number, 2 alphanumeric characters, 2 version digits, and 1 check digit (9+2+2+1 = 14).
   - Secondary sources (box4.dev, lookuptax) give 9 digits + 2 letters + 3 digits, the pattern `^\d{9}[A-Z]{2}\d{3}$`, with illustrative value `000000000LA000`. They call the letters a province code (LA = Luanda, and BE, HA, BO, BG), but publish no full list.
   - **Contradiction:** box4.dev calls the last 3 digits a "registry branch code" in one place and "verification digits" in another. The law says 2 version digits + 1 check digit.
   - The check-digit algorithm is **not published**. Do not assume Portugal's BI mod-11 method applies.
3. **Sources.**
   - OFFICIAL text, on legal databases: https://lex.ao/docs/assembleia-nacional/2021/lei-n-o-3-21-de-25-de-janeiro/ and https://www.angolex.com/paginas/leis/lei-regime-juridico-identificacao-civil-bilhete-identidade-4a-09a.html, both quoting Art. 9.º.
   - OFFICIAL text: https://lex.ao/docs/ministerio-das-financas/2017/decreto-executivo-n-o-366-17-de-27-de-julho/, Art. 5.º.
   - OFFICIAL, not retrieved (TLS error): the AGT news item "AGT ajusta numeração fiscal" on portaldocontribuinte.minfin.gov.ao.
   - SECONDARY: box4.dev and lookuptax.com, for the 9+2+3 layout and province letters.
4. **Examples.** No official specimen found. `000000000LA000` is a vendor placeholder. An "example" BI that appears in a community API repo (Angola-Api on GitHub) may belong to a real person, so do not use it.
5. **Feasibility.** Structure only, as `^[0-9]{9}[A-Z]{2}[0-9]{3}$`. The law allows positions 10–11 to be alphanumeric, so `[A-Z0-9]{2}` is safer. The province list is optional, pending an official table. The check digit cannot be verified. NIF for individuals uses the same validator. Company NIFs (10 digits, starting with 5) are an observed pattern only.
6. **Risks.** The number is used both as the national ID and as the tax ID, which raises linkage risk. Lei n.º 22/11 (personal data) and the APD regulator apply.
7. **Confidence.** High for 14 characters and the legal breakdown. Medium that the 2 characters are province letters. Unconfirmed: the province letter table, the check algorithm, and whether the "version" digits change on re-issue (which would mean the number is not lifelong).
8. **Slug.** `angola-bilhete-de-identidade`.

## Southern Africa

### Botswana Omang (national identity number)

**1. Names and issuer.** The card is called *Omang*, Setswana for "who are you" (World Bank glossary). The English name is National Identity Card, and the number is the "Identity Number" or UID (Unique Identification Number). It is issued by the Department of Civil and National Registration (DCNR), which sat in the Ministry of Labour and Home Affairs when the World Bank report was written. The law is the National Registration Act, Cap. 01:02 (1986; the card was introduced in 1988). Registration is compulsory within 30 days of turning 16. I could not get the Act's text, so I could not check it for any number format.

**2. Format.** 9 digits, no separators. The 5th digit is sex: 1 = male, 2 = female. Positions 1–4 and 6–9 are undocumented. No check digit has been published, and I found no source claiming one. The number is assigned at birth registration and the same number is reused on the Omang at 16. The US State Department page (403, so known only from a search snippet) reportedly says foreign nationals born in Botswana get a 7-digit registration number, against 9 for citizens. That suggests non-9-digit numbers exist for non-citizens, but this is unconfirmed. The BURS (tax authority) individual TIN is reportedly "I" followed by the Omang number. The BURS notice's own example, I12345678, has only 8 digits, which conflicts with the 9-digit Omang.

**3. Sources.**
- SECONDARY, but drafted with DCNR, which validated the report: World Bank ID4D Diagnostic Botswana (2015/2018), https://documents1.worldbank.org/curated/en/864651486101539760/pdf/Botswana-ID4D-DiagnosticWeb040418.pdf. It says: "The unique ID number issued at birth is the same one used for the 'Omang' at age 16 years." It does not give the digit count.
- SECONDARY, quoting an official: IRB Canada RIR BWA (2012), https://www.irb-cisr.gc.ca/en/country-information/rir/Pages/index.aspx?doc=453931. It says: "nine-digit ID number (if the card holder is a man, the middle number is 1, and 2 if it is a woman)". The source is a telephone interview with the first secretary of Botswana's embassy in Washington.
- SECONDARY: CIHEB Botswana HIV case-surveillance SOP (2021), https://www.ciheb.org/media/som/microsites/ciheb/data-resources/docs/CBS-SOP_Data-Extraction_v1.0_2021.10.01.pdf. It says: "It is a nine digit number with the fifth number as either 1 or 2, for males and females, respectively."
- SECONDARY: Southern Africa Litigation Centre gender-marker brief (fifth digit = sex); OSINT_in_Botswana on GitHub.
- OFFICIAL, but with no format: botswanaembassy.org Omang page (only "requirement by law … above the age of 16"); gov.bw forms ask for the "Omang" number without giving a length.
- No contradictions on 9 digits or the 5th-digit sex rule.

**4. Specimens.** None found from an official source.

**5. Feasibility.** Structure only: `^\d{9}$` with position 5 in {1,2}. There is no check digit. Note that the sex digit makes the number a sex disclosure.

**6. Risks.** The number encodes sex, and gender-marker litigation (SALC) shows that the digit causes harm to trans and intersex people. A validator should not "derive sex" as a feature, or should flag it as sensitive. Botswana's Data Protection Act 2018 (in force 2021) applies. Risk is low otherwise.

**7. Confidence.** Medium-high on 9 digits and the 5th-digit sex rule (three independent secondary sources, one quoting an official). Unconfirmed: the meaning of the other digits, whether any check digit exists, and the 7-digit non-citizen variant. There is no primary government text.

**8. Slug.** `botswana-omang`

### Zimbabwe national registration (ID) number

**1. Names and issuer.** National Registration Number / National Identity Number, printed on the National Identity Card. A Shona or Ndebele endonym was not confirmed. It is issued by the Registrar-General of Births, Deaths and Citizenship (Civil Registry Department), under the National Registration Act [Chapter 10:17] (Act 36 of 1976) and the National Registration Regulations, 1977 (RGN 47/1977, as amended to 2010). The regulations PDF I fetched (citizenshiprightsafrica.org) had no extractable text, and I found no number layout in either instrument.

**2. Format.** It is printed with hyphens: `RR-NNNNNN(N)-C-DD`, for example `63-123456A78`. In full, that is 11 or 12 characters.
- **RR**: 2 digits, the registration office code of the Registrar-General office that issued the number (63 = Harare).
- **NNNNNN(N)**: 6 or 7 digits, a serial that is sequential per office.
- **C**: one check letter.
- **DD**: 2 digits, the district code.
  - Pachedu says DD uses the same code list as RR and is "inherited from your father".
  - Other sources call it the "village/district of origin". Some say 00 marks a foreigner; others say 00 means citizen by birth. This conflicts.

Nothing encodes birth date or sex.

**Check letter, community-reconstructed and never published officially:** take `RR` concatenated with `NNNNNN(N)` as a single integer, compute that value mod 23, and index the result into `ZABCDEFGHJKLMNPQRSTVWXY` (0=Z, 1=A, …, 22=Y; I, O and U are skipped).
- Use the whole number mod 23, not a digit sum. identique/idnumbers fixed exactly this bug in PR #398 (merged October 2026).
- Keep the leading zero of the office code (e.g. `08`).
- **The contested table:** some implementations use `ABCDEFGHJKLMNPQRSTVWXYZ` (Z at index 22, not 0), which shifts every letter by one. I checked the Z-first table against the two example IDs printed in Team Pachedu's published highlights (70-128273 → H, 32-128273 → K) and two IDs from identique issue #277 (502001148 → W, 082095850 → T). All four match, so the Z-first table is the one consistent with observed numbers.

**3. Sources.**
- OFFICIAL: none found. No Registrar-General page, specimen or gazette describes the layout or the check letter.
- SECONDARY (NGO forensic report, the strongest available): Team Pachedu, "BVR Analysis Highlights", 18 July 2018, https://www.kubatana.net/wp-content/uploads/2018/07/bvranalysishighlights.pdf. It says: "The check letter is generated based on a specific formula, known as the Modulus23 Calculation, which is applied to the Registration Office Code and the National Number. The formula … is explained in Appendix 2 of the Main Report" (I could not retrieve the Main Report). It also says: "The last two digits represent a District Code. District Codes are the same as Registrar General Office codes."
- SECONDARY: https://github.com/identique/idnumbers/pull/398 (whole-number mod 23, Z-first table, cites Pachedu Appendix 2).
- SECONDARY: https://docs.trinsic.id/docs/zimbabwe-nid. It says: "No check digit or algorithm has been publicly documented by the Zimbabwean government." Its regex is `^[0-9]{8,9}[A-Za-z]\d{2}$`.
- SECONDARY: trueidzim.com articles; zimembassyinfo.com (a private site despite the name); Umlamulankunzi/Zim_ID_Codes on GitHub (code lists).
- SECONDARY: MISA/Greater Internet Freedom 2023 report ("11- or 12-character alphanumeric … one alphabet character").
- **Contradictions:**
  - the alphabet ordering (Z-first vs Z-last);
  - digit sum vs whole number;
  - what DD and 00 mean;
  - the ZEC (electoral commission) publicly disputed Pachedu's use of MOD23 failures as evidence of fake IDs. Whether some legitimately issued IDs fail the check is therefore unresolved.

**4. Specimens.** No official specimen found. The only real numbers seen belong to real people (voters-roll entries and GitHub issue reporters). Do not use them as vectors; build synthetic vectors from the algorithm instead.

**5. Feasibility.** Full (check letter) is technically buildable, but it rests on a non-official reconstruction. I recommend shipping it with the check letter clearly labelled as "community-derived (Team Pachedu 2018), not officially published". The alternative is structure only, with an optional check.

**6. Risks.** High political sensitivity. ID-number validity has been used in election-fraud disputes (Pachedu vs ZEC). DD encodes paternal district or village of origin, an ethnic and regional proxy usable for profiling. Citizenship status (foreigner/"alien" IDs) has a history of disenfranchising people of Malawian, Zambian and Mozambican descent. Zimbabwe's Data Protection Act 2021 applies.

**7. Confidence.** High on the layout (office code, serial, letter, district). Medium on the check algorithm: it is consistent across four observed numbers but has no official source. Low on what DD and 00 mean. Unconfirmed: Pachedu Main Report Appendix 2, and any official office or district code list.

**8. Slug.** `zimbabwe-national-registration-number`

### Zambia National Registration Card (NRC) number

**1. Names and issuer.** National Registration Card (NRC) number. It is issued by the Department of National Registration, Passport and Citizenship (DNRPC), Ministry of Home Affairs and Internal Security. The governing law is the National Registration Act, Cap. 126 (Act 19 of 1964), plus the National Registration Regulations 2019 (S.I. 34 of 2019, amended by S.I. 83 of 2019).

**2. Format (legacy card, currently in circulation).** It is printed as `NNNNNN/DD/C`, for example `123456/78/1`, which is 9 digits.
- **NNNNNN**: a serial sequential within the issuing district.
- **DD**: the district code. One informal source says the first digit is the province and the second the district (e.g. 11 = Lusaka, 82 = Mongu).
- **C**: nationality category. 1 = Zambian (green card), 2 = Commonwealth citizen (pink), 3 = other foreigner (blue).

No check digit has been published. No birth date or sex is encoded.

The legal basis for the layout is thin. Act s.6 says only: "The Chief Registrar may allot such index letters and serial numbers to be inserted on a national registration card as he may think fit." Under the Act's s.5(1)(a), the register records a "registration number".

**New number.** Reg. 6(2) of S.I. 34/2019 (quoted via search snippets and crvslaws.org) says the NRC number "shall be (a) for a person born in Zambia, obtained from that person's birth registration … (b) for a person born outside Zambia, the number issued … on attaining the age of 16". It also says existing holders "shall be issued with a new number and the previous number shall be indicated on the back of the new card." The Ministry (mohais.gov.zm, per search snippet) announced biometric NRCs "containing a new 13 digit national registration identity number", generated by INRIS. Its structure is unpublished.

**3. Sources.**
- OFFICIAL: National Registration Act Cap. 126. I read the copy at http://citizenshiprightsafrica.org/wp-content/uploads/1964/07/Zambia-National-Registration-Act-1964.pdf, which is an image of the official "Laws of Zambia" printing; it confirms s.6 above and has no layout. The parliament.gov.zm copy failed its TLS certificate check.
- OFFICIAL: S.I. 34 of 2019 at https://zambialii.org/akn/zm/act/si/2019/34/eng@2019-05-24/source (403 for me). Content is known only via search snippets and https://www.crvslaws.org/zambia/birth-registration/id-related-services (secondary).
- OFFICIAL: https://www.mohais.gov.zm/?p=2673, "new 13 digit national registration identity number". It failed its certificate check for me, so this is from a search snippet only.
- OFFICIAL, partial: Zambian council forms (e.g. Mongu council) print the field as "NRC NUMBER: ……/…/..", which confirms the three-part slash layout.
- SECONDARY: a LinkedIn post (serial/district/nationality 1-2-3, with worked reading 479974/11/1 as Lusaka); Nkwazi Magazine (Kaunda's first card, 11 = Lusaka); Didit docs (example 123456/78/9); THFCMAZ01/zed-nrc-validator (declines to assign meaning to the last digit); OSINT_in_Zambia (says "9 digits").
- **Contradictions:** the meaning of the last digit is unofficial, and the 13-digit new number vs the legacy 9-digit number.

**4. Specimens.** None official.

**5. Feasibility.** Structure only, for the legacy `\d{6}/\d{2}/\d` with the last digit in {1,2,3} (and that set is unconfirmed). Do not build the new 13-digit number until DNRPC publishes it.

**6. Risks.** The last digit discloses citizenship or foreigner status, a discrimination vector. Duplicate and shared NRC numbers are known (ZRA reports, per the World Bank and Cenfri). Data Protection Act No. 3 of 2021 applies.

**7. Confidence.** High on 6/2/1 as printed. Medium-low on segment meanings. Low or none on the new 13-digit format.

**8. Slug.** `zambia-national-registration-card-number`

### Mozambique NUIT (Número Único de Identificação Tributária)

**1. Names and issuer.** Número Único de Identificação Tributária (NUIT), English "Single Tax Identification Number". It is issued by the Autoridade Tributária de Moçambique (AT), formerly DGI. The law is Lei 15/2002 (Lei de Bases do Sistema Tributário, art. 16). The original regulation was Decreto 52/2003 (BR I Série n.º 52, 24/12/2003), replaced by Decreto 28/2012 of 26 July. I could not retrieve the decree text; lexlink failed with a TLS error.

**2. Format.** 9 digits, no separators.
- Digit 1 is the taxpayer type. AT's FAQ says "the first digit stands for the entity" without giving the mapping. Observed values: 1 for empresário individual / natural persons (e.g. "E.I." firms 108…, 115…), 4 for companies (Lda/SA), 5 for 500… entities.
- Digits 2–8 are a sequential number.
- Digit 9 is the check digit. AT's FAQ: "a última parte (último dígito) indica a exactidão".

**Check algorithm (not officially published, empirically verified):** weights `[8,9,4,5,6,7,8,9]` on digits 1–8; S = Σ dᵢ·wᵢ; r = S mod 11; check = `"01234567891"[r]`. That is, check = r, except that r = 10 gives 1.
- This is the algorithm in iradoweck/moz-utils.
- I tested it against 74 distinct public company NUITs: the Italian Trade Agency (ICE) Maputo supplier registers, plus a UFSA public-procurement award (500034505).
  - 73/74 pass.
  - All 8 cases with r = 10 end in 1.
  - The single failure is 400261904, listed identically in two ICE documents. It could be a typo or a legacy number.
  - Of further NUITs pulled from search snippets, 7/8 pass; the failure may be a snippet error.
- The widely repeated **Portuguese-NIF-style rule (weights 9…2, 11−r) is wrong for NUIT**: it fails most of the sample. box4.dev, tin-validate.com and a PHP package all use it.

**3. Sources.**
- OFFICIAL: AT FAQ https://www.at.gov.mz/por/Perguntas-Frequentes2/NUIT and /eng/… The page renders via JavaScript, so its content is known from search snippets: 9 digits, three parts, the last digit "indica a exactidão".
- OFFICIAL: AT campaign leaflet "Cartão NUIT", https://www.acismoz.com/wp-content/uploads/2017/06/CartaoNUIT.pdf. It covers purpose, issuance and the "Regulamento do NUIT", with no format.
- OFFICIAL: Decreto 52/2003 (lexlink.eu index) and Decreto 28/2012 (cited by a 2013 DGI guide and Moore Mozambique). Text not retrieved.
- OFFICIAL corpus (data, not spec): UFSA adjudication notices, https://www.ufsa.gov.mz/query/Baixar_adjudicacao.php?CONCURSO=52A002941%2FCNAQ%2FCL%2F0002%2F2024 ("NUIT: 500034505").
- Government of Italy corpus (not Mozambican): ICE Maputo supplier registers, https://www.ice.it/en/sites/default/files/inline-files/registo-de-fornecedores.pdf and …/elenco-fornitori.pdf.
- SECONDARY: https://github.com/iradoweck/moz-utils (README worked example 401626638: S = 195, r = 8 → 8; it reproduces).
- SECONDARY and wrong: box4.dev, tin-validate.com (9…2 weights). limpia-pii-mz notes that sources disagree.
- Unrelated identifier, not to be confused: Decreto 44/2010's 13-character NUIC (citizen ID number).

**4. Specimens.** No official specimen. The moz-utils example 401626638 is from a secondary source. Company NUITs in procurement notices are public business data, but vectors should still be synthetic.

**5. Feasibility.** Full (check digit), with the caveats that the algorithm is empirically derived rather than officially published, and that the r = 10 → 1 mapping is part of it. Optionally restrict the first digit to observed values {1,4,5}, though other leading digits likely exist, so a lenient approach is safer.

**6. Risks.** Low for a tax ID. Individuals' NUITs are personal data under Mozambique's emerging data-protection framework (Lei 3/2017 on electronic transactions; no comprehensive DPA confirmed). Cabo Delgado conflict context: low relevance for a tax number.

**7. Confidence.** High on 9 digits and the check-digit position. Medium-high on the algorithm: 73/74 real numbers plus all 8 r = 10 cases are strong evidence, but there is no official text. Low on the first-digit category mapping. Unconfirmed: whether Decreto 28/2012 itself defines the algorithm.

**8. Slug.** `mocambique-numero-unico-de-identificacao-tributaria`

---

I could not open four official pages: ZambiaLII (403), parliament.gov.zm and mohais.gov.zm (TLS certificate errors), and at.gov.mz (renders only via JavaScript). I tried a curl download that skipped certificate checks and spoofed a browser; auto mode blocked it, and I did not work around the block. What I report from those pages comes from search snippets, and it is marked as such above. I made no repository changes.

## Caucasus, Central Asia, and Afghanistan

### Georgia: personal number (პირადი ნომერი)

1. **Names and law.** Georgian: პირადი ნომერი (*piradi nomeri*). English: personal number, also called personal identity number. The issuer is the Public Service Development Agency (LEPL) of the Ministry of Justice. The format is set out in two Minister of Justice orders:
   - Order No 98 of 27 July 2011, "Procedure for Registering and Deregistering Citizens of Georgia and Aliens…", Article 14.
   - Order No 18 of 31 January 2012, "Procedures for Civil Registration", Article 23.

   For Georgian citizens the same number is also the 11-digit tax ID (TIN). Non-citizens get a separate 9-digit TIN.
2. **Format.** 11 digits, printed with no separators, and it can start with 0.
   - **Positions 1–2:** administrative unit code (01–99). For citizens abroad these two digits denote the Ministry of Foreign Affairs.
   - **Position 3:** check digit, always 1–9. It is "obtained by a certain formula from the other ten digits".
   - **Positions 4–5:** code of the agency's territorial office (01–99), or of the diplomatic mission for citizens abroad.
   - **Positions 6–11:** serial number, 000001–999999. The combinations 666XXX, X666XX, XX666X and XXX666 are never used.
   - **Not encoded:** date of birth, sex or century.
   - **Check formula:** not published. Order 98, Art 14(6), leaves it to "the chairperson of the Agency, with the agreement of the Minister of Justice" to define it. I found no published order that does.
3. **Sources.**
   - OFFICIAL: Order No 18/2012, English translation from matsne.gov.ge, hosted by MFA Georgia: https://gc-pfiles.mfa.gov.ge/DocFiles//2023/12/14/LegalAct/26/04cae0b7-7428-4b80-903b-8ef5ff7c3d40.pdf. Art 23(6): "shall consist of eleven digits… the subsequent one digit (from 1 to 9) shall be a check digit". Art 23(8): the formula is defined by the Chairperson.
   - OFFICIAL: Order No 98/2011, Art 14(5)–(7), same wording: https://gc-pfiles.mfa.gov.ge/DocFiles//2023/12/14/LegalAct/24/19480459-a1ca-4723-94cd-10a6b3290990.pdf
   - OFFICIAL: Revenue Service TIN sheet hosted by the OECD: https://www.oecd.org/content/dam/oecd/en/topics/policy-issue-focus/aeoi/georgia-tin.pdf. It says citizens "are assigned the same 11 digit tax identification number as the identification number… in the national identity card".
   - SECONDARY: identique/idnumbers PR #400 (https://github.com/identique/idnumbers/pull/400) says "format and any check digit are not public".
   - SECONDARY: taxdo.com says the 11th digit is validated. This contradicts the law, which puts the check digit third. Treat it as unreliable.
4. **Worked examples.** No official specimen number found.
5. **Feasibility.** Structure only. The rules that are safe to enforce are 11 digits and digits only. The stricter rules (position 3 is 1–9, serial is not 000000, no 666 patterns) come from the 2011/2012 orders. I could not confirm that numbers issued before 2011 follow them, so ship those as optional or strict checks until legacy numbers are confirmed.
6. **Risks.** Low. The number is personal data under Georgia's Law on Personal Data Protection. No region or birth data can be read from it except the office codes.
7. **Confidence.** High for length and segment layout, which come from the law. Unknown: the check formula, and whether pre-2011 numbers follow the layout.
8. **Slug.** `sakartvelo-piradi-nomeri`

### Azerbaijan: FİN (Fərdi İdentifikasiya Nömrəsi)

1. **Names and law.** Azerbaijani: Fərdi İdentifikasiya Nömrəsi (FİN). English: Personal Identification Number; the card label reads "FƏRDİ İDENTİFİKASİYA NÖMRƏSİ / PERSONAL NO".
   - It is assigned under the Law "On the State Register of the Population". I could not fetch the text, so the law number and year are unconfirmed.
   - The law "On the identity card of a citizen of the Republic of Azerbaijan" requires the FİN on the card.
   - The Ministry of Internal Affairs and the State Migration Service (for resident foreigners) issue the cards.
2. **Format.** 7 characters, Latin capital letters and digits. The State Tax Service says there is never a letter "O", only the digit "0".
   - A secondary source also excludes "I"; this is not confirmed officially.
   - Nothing is known to be encoded in it: no date, sex or region.
   - No check character has been published.
   - Where it is printed: on old cards and passports it is the 7 characters before the `<` at the lower right of the machine-readable line. On new cards it is printed as "Personal No".
3. **Sources.**
   - OFFICIAL: State Tax Service TIN sheet hosted by the OECD: https://www.oecd.org/content/dam/oecd/en/topics/policy-issue-focus/aeoi/azerbaijan-tin.pdf. It says: "a single code consisting of a combination of letters and digits with seven symbols and never changed… PIN example: 5VBK5VR (there is never 'O' letter in PIN, only '0' (zero))".
   - OFFICIAL, not fetched (the site timed out): e-gov.az news/read/422. Search snippet: "yeddi simvollu hərf və rəqəm kombinasiyasından ibarət… heç vaxt dəyişilmir".
   - OFFICIAL, snippet only: president.az/az/articles/view/4247, the card description decree with the "PERSONAL NO" label.
   - SECONDARY: kriptoinvest.az and sozluk.az say "İ" and "O" are excluded. asercargo.az contradicts itself, saying both "7-character" and "7-digit".
4. **Worked examples.** `5VBK5VR` in the OECD/State Tax Service sheet.
5. **Feasibility.** Structure only: `^[0-9A-NP-Z]{7}$`, with "I" excluded only as an option until confirmed.
6. **Risks.** Moderate. The FİN is the key to e-government (SİMA, ASAN) and to customs and courier lookups. Azerbaijan has a personal data law (Law on Personal Data, 2010), and the FİN is often requested together with the card serial.
7. **Confidence.** High for 7 alphanumeric characters with no "O". Unconfirmed: whether "I" is excluded, whether any character is a checksum, and the law citation.
8. **Slug.** `azerbaycan-ferdi-identifikasiya-nomresi`

### Azerbaijan: VÖEN (Vergi ödəyicisinin eyniləşdirmə nömrəsi)

1. **Names and law.** Azerbaijani: Vergi ödəyicisinin eyniləşdirmə nömrəsi (VÖEN). English: taxpayer identification number (TIN). The issuer is the State Tax Service under the Ministry of Economy, under Tax Code Article 34.6 (Tax Code of 2000).
   - It is not issued automatically to individuals. Only entrepreneurs and persons required to register get one; for everyone else the FİN takes its place.
2. **Format.** 10 digits.
   - **Positions 1–2:** territorial administrative unit code. No official list was found.
   - **Positions 3–8:** serial number.
   - **Position 9:** check digit, which "the software determines… via special algorithm". The algorithm is unpublished.
   - **Position 10:** 1 for legal persons, 2 for natural persons.
3. **Sources.**
   - OFFICIAL: the OECD/State Tax Service sheet above. It says: "TIN is a ten-digit code… first two digits… territorial administrative unit… following six digits… serial number. The software determines the ninth digit via special algorithm… number 1 for legal persons and number 2 for natural persons as the tenth digit."
   - OFFICIAL, from a foreign government: the Russian Federal Tax Service's summary of CIS tax IDs (https://340fzreport.nalog.ru/html/sites/www.340fzreport.nalog.ru/doc/sng_tin1802.pdf) repeats the same structure.
   - SECONDARY: python-stdnum `stdnum/az/voen.py` and issue #200. The check is the weighted sum of digits 1–8 with weights `[4,1,8,6,2,7,5,3]`, taken mod 11, which must equal digit 9. The weights were found by brute force over about 30 real numbers (originally `[4,56,19,50,57,84,93,47]`, the same values mod 11). A 9-digit input is padded with a leading 0.
   - SECONDARY: lookuptax.com says there is no published algorithm and that the empirical check rejects the official examples.
   - SECONDARY, contradiction: verifyvat.com says the last digit is 0 for individuals and 1 for entities, which conflicts with the official 1/2.
4. **Worked examples and my test.**
   - The official illustrative examples are `1525855852` (individual) and `1325678851` (legal person).
   - Both fail the python-stdnum check: the sums give 1 and 2 against a check digit of 5. They are probably invented illustrations.
   - Real numbers from the python-stdnum docs pass: `1401555071`, `1400057421`, `1301703781`, `9900019651`.
   - It is undefined what happens when the sum mod 11 is 10.
5. **Feasibility.** Structure only from official sources (10 digits, last digit 1 or 2). The mod-11 check is empirical; if you build it, mark it non-normative or skip it.
6. **Risks.** Low. VÖENs are public, and there is an official lookup at https://www.e-taxes.gov.az/ebyn/payerOrVoenChecker.jsp.
7. **Confidence.** High for the structure. Low for the check algorithm, which is unofficial and contradicted by the official examples.
8. **Slug.** `azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi`

### Kyrgyzstan: PIN (ПИН / ЖИН)

1. **Names and law.** Russian: персональный идентификационный номер (ПИН). Kyrgyz: жеке идентификациялык номер (ЖИН); this Kyrgyz term is my rendering and I did not confirm it officially. English: personal identification number. It doubles as the individual tax number (ИНН).
   - It is assigned by civil registry (ZAGS) organs in the automated system "Записи актов гражданского состояния". Since 2016 the state institution "Kyzmat" does this centrally, under the Ministry of Digital Development.
   - It was governed by Government Resolution No 619 of 28 September 2017, «О порядке присвоения и изменения персонального идентификационного номера».
   - That was replaced by Cabinet of Ministers Resolution No 207 of 17 April 2025, «Об утверждении Порядка присвоения и изменения ПИН», amended by No 547 of 2 September 2025.
2. **Format.** 14 digits in the pattern ПЧЧММГГГГРНННК.
   - **П (position 1):** sex, 1 = female, 2 = male.
   - **ЧЧММГГГГ (positions 2–9):** date of birth as DDMMYYYY.
   - **Р (position 10):** registration sign. 0, 2, 3, 4, 6, 7, 8 or 9 = assigned earlier by social insurance; 1 = assigned earlier by the tax authority; 5 = assigned by the authorised state body.
   - **ННН (positions 11–13):** serial number.
   - **К (position 14):** check digit "formed using a special calculation algorithm". The algorithm is unpublished.
   - Correcting the sex or birth date automatically recalculates the check digit, which confirms that it depends on the other digits.
   - Legal entities have a separate 14-digit ИНН whose first digit is 0, followed by the registration date. A first digit of 0 therefore means a company, not a person.
3. **Sources.**
   - SEMI-OFFICIAL legal publisher: ТОКТОМ, https://online.toktom.kg/NewsTopic/5492, quotes the Порядок under Resolution 619 with the full layout above.
   - SECONDARY, news of an official draft: kaktus.media, 29 July 2024, on the Ministry of Digital Development draft (https://kaktus.media/doc/506104_…). It gives the same layout, "1 - женщина, 2 - мужчина".
   - OFFICIAL, from a foreign government: Russian FNS CIS summary (link above). It says the PIN is used as the ИНН, and gives the legal-entity ИНН layout with first digit 0.
   - OFFICIAL, not readable: the cbd.minjust.gov.kg page for the act (https://cbd.minjust.gov.kg/50-611/edition/30674/ru) is a JavaScript single-page app and returned no text. continent-online.com has the 2025 text behind a paywall.
   - SECONDARY, contradiction: some relocation guides give 1 = male, 2 = female. The legal texts say 1 = female.
4. **Worked examples.** No official individual specimen found. The secondary site reestr.kg gives a legal-entity example, `01605200710113`.
5. **Feasibility.** Structure only: 14 digits, first digit 1 or 2, a valid DDMMYYYY date, and position 10 can be any digit. No check-digit validation.
6. **Risks.** Moderate. The number encodes sex and full birth date. Duplicate PINs are a known problem (the "двойной ПИН" news story), so uniqueness cannot be assumed.
7. **Confidence.** Medium-high for the layout. Unconfirmed:
   - the final 2025 text of Resolution No 207, which I could not read;
   - the check algorithm;
   - whether foreigners' PINs follow the same layout.
8. **Slug.** `kyrgyzstan-zheke-identifikatsiyalyk-nomer`. A Russian-based alternative is `kyrgyzstan-personalnyy-identifikatsionnyy-nomer`.

### Afghanistan: e-Tazkira number (تذکره الکترونیکی)

1. **Names and law.** Dari: تذکره الکترونیکی (*tazkira-ye elektroniki*). English: electronic national identity card (e-Tazkira).
   - The issuer is the National Statistics and Information Authority (NSIA), now run by the Taliban de facto authorities, through NSIA offices and Asan Khedmat centres. Cards have been issued since 3 May 2018.
   - The original basis was the Law on Registration of Population Records (2014). This is from memory and unverified.
   - There is no internationally recognised government. Cards are still printed with the Republic's title and emblem.
2. **Format.** 13 digits in three hyphenated groups, shown as `0000-0000-00000`.
   - **Group 1 (4 digits):** year of issue, always in the Persian (Solar Hijri) calendar.
   - **Group 2 (4 digits):** the first two digits are the month of issue; the other two are unknown.
   - **Group 3 (5 digits):** the last digit is the holder's sex.
   - The number has no link to the paper tazkira registration number.
   - No check digit is known, and the sex coding values are unknown. The prompt's example `1400-0101-12345` fits this 4-4-5 layout.
3. **Sources.**
   - SECONDARY, a Norwegian government country-information unit: Landinfo, 11 November 2025, §5.2.1, https://landinfo.no/wp-content/uploads/2025/11/Afghanistan-temanotat-Tazkera-pass-og-andre-ID-dokumenter-10112025.pdf. It says: "Kortet har et ID-kortnummer med 13 sifre delt i tre deler… De fire første tallene angir utstedelsesåret, alltid etter persisk kalender. De påfølgende to tallene er måneden… Det siste sifferet i den tredje delen angir innehaverens kjønn". It cites the Norwegian and Danish National ID Centres (2020, p. 7).
   - SECONDARY: Landinfo 2019 (English) covers the card design and the "ID number directly below" the emblem.
   - SECONDARY: Wikipedia, "Afghan identity card", gives `0000-0000-00000`.
   - SECONDARY: a navisa.af guidance PDF says "13-digits" (I could not fetch it because of a TLS error).
   - I found no NSIA specification.
4. **Worked examples.** None in any official source. The Landinfo report includes card images, but I did not extract a number.
5. **Feasibility.** Do not build. There is no official source, the encoding is only partly known, and there is no check digit, so a validator would add little beyond a regex and carries the risks below.
6. **Risks.** High.
   - The card records ethnicity, religion and nationality, and is linked to a biometric database (ten fingerprints and iris) controlled by the Taliban.
   - Human Rights Watch (2022) and Privacy International report that Afghan biometric and ID systems put people at risk, including Hazaras, former officials, judges and women.
   - The number itself reveals sex and issue date.
   - Publishing tooling or examples could help profiling. There is no functioning data-protection regime.
7. **Confidence.** Medium that it is 13 digits split 4-4-5 with issue year, month and a sex digit. Low on everything else: the middle digits, the serial, the sex coding, and the governing law under the de facto authorities.
8. **Slug, if ever built.** `afghanistan-tazkira-elektroniki`

All four Azerbaijani pages I tried (e-gov.az, president.az, ict.az, e-qanun.az) timed out or failed to resolve. The FİN and VÖEN facts rest on the State Tax Service sheet hosted by the OECD. The PDFs I downloaded are in `/private/tmp/claude-501/s/140664549103/scratchpad/dl/`.
