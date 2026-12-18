#!/bin/bash
# Create the public repository publicprojects-io/<crate> for each identifier listed in
# repos() below, and push that identifier's history to its main branch. One repository is created
# about every 50 minutes (a random 35-66), so that the whole list takes about four days.
#
#   generator/create-repos.sh start    run in the background; the terminal can be closed
#   generator/create-repos.sh status   show what is done, what is left, and the latest log lines
#   generator/create-repos.sh stop     stop it (a push that has begun is finished first)
#   generator/create-repos.sh run      run in the foreground
#
# Progress is read from GitHub: repositories that already have content are skipped. So after a
# restart of the computer, or a stop, "start" again carries on with what is left.
#
# Settings (environment): MIN_WAIT and MAX_WAIT in seconds, DRY_RUN=1 to create and push nothing,
# STATE_DIR for the log and process id.

set -u
ORG=publicprojects-io
COMMIT=a12d3c85          # the "Bump all packages to version 0.1.1" commit, whatever is checked out
MIN_WAIT=${MIN_WAIT:-2100}
MAX_WAIT=${MAX_WAIT:-3960}
DRY_RUN=${DRY_RUN:-}
STATE_DIR=${STATE_DIR:-$HOME/Library/Logs/publicprojects-create-repos}
LOG=$STATE_DIR/create-repos.log
PID_FILE=$STATE_DIR/pid
MAX_PASSES=5             # failures are tried again on the next pass over the list

here=$(cd "$(dirname "$0")" && pwd) || exit 1
self=$here/$(basename "$0")
cd "$here/.." || exit 1
mkdir -p "$STATE_DIR" || exit 1
export GIT_SSH_COMMAND="ssh -o BatchMode=yes -o ConnectTimeout=30" GH_PROMPT_DISABLED=1

say() { echo "$(date -u +%FT%TZ) $*"; }
repos() {   # crate TAB description
  cat <<'REPOS'
al-imarat-raqm-al-huwiyah	Validate the Emirates ID Number of United Arab Emirates: 15 language packages and a language-neutral specification.
al-jazair-al-raqm-al-tarifi-al-watani	Validate the National Identification Number (NIN) of Algeria: 15 language packages and a language-neutral specification.
al-kuwayt-al-raqm-al-madani	Validate the Civil ID Number of Kuwait: 15 language packages and a language-neutral specification.
al-urdun-al-raqm-al-watani	Validate the National Number of Jordan: 15 language packages and a language-neutral specification.
alba-community-health-index	Validate the Community Health Index (CHI) Number of Scotland: 15 language packages and a language-neutral specification.
angola-bilhete-de-identidade	Validate the Identity Card Number (BI) of Angola: 15 language packages and a language-neutral specification.
aotearoa-national-health-index	Validate the National Health Index (NHI) Number of New Zealand: 15 language packages and a language-neutral specification.
argentina-codigo-unico-de-identificacion-laboral	Validate the Unique Labour Identification Code (CUIL) of Argentina: 15 language packages and a language-neutral specification.
as-saudiyah-raqm-al-huwiyah-al-wataniyah	Validate the National Identification Number of Saudi Arabia: 15 language packages and a language-neutral specification.
australia-individual-healthcare-identifier	Validate the Individual Healthcare Identifier (IHI) of Australia: 15 language packages and a language-neutral specification.
australia-tax-file-number	Validate the Tax File Number (TFN) of Australia: 15 language packages and a language-neutral specification.
azerbaycan-ferdi-identifikasiya-nomresi	Validate the Personal Identification Number (FIN) of Azerbaijan: 15 language packages and a language-neutral specification.
azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi	Validate the Taxpayer Identification Number (VOEN) of Azerbaijan: 15 language packages and a language-neutral specification.
bangladesh-national-identity-card	Validate the National Identity Card Number (NID) of Bangladesh: 15 language packages and a language-neutral specification.
belgique-numero-de-registre-national	Validate the National Register Number (NRN) of Belgium: 15 language packages and a language-neutral specification.
bharat-aadhaar	Validate the Aadhaar of India: 15 language packages and a language-neutral specification.
bharat-ayushman-bharat-health-account-number	Validate the Ayushman Bharat Health Account (ABHA) Number of India: 15 language packages and a language-neutral specification.
brasil-cartao-nacional-de-saude	Validate the National Health Card (CNS) of Brazil: 15 language packages and a language-neutral specification.
bulgaria-edinen-grazhdanski-nomer	Validate the Uniform Civil Number (EGN) of Bulgaria: 15 language packages and a language-neutral specification.
canada-social-insurance-number	Validate the Social Insurance Number (SIN) of Canada: 15 language packages and a language-neutral specification.
cesko-cestovni-pas	Validate the Czech Passport Number of Czech Republic: 15 language packages and a language-neutral specification.
cesko-rodne-cislo	Validate the Birth Number / National Identification Number of Czech Republic: 15 language packages and a language-neutral specification.
chile-rol-unico-nacional	Validate the Unique National Role (RUN) of Chile: 15 language packages and a language-neutral specification.
colombia-cedula-de-ciudadania	Validate the Citizenship Card Number of Colombia: 15 language packages and a language-neutral specification.
costa-rica-cedula-de-identidad	Validate the Identity Card Number of Costa Rica: 15 language packages and a language-neutral specification.
cymru-rhif-y-gwasanaeth-iechyd-gwladol	Validate the National Health Service (NHS) Number of Wales: 15 language packages and a language-neutral specification.
danmark-personnummer	Validate the Personal Identification Number (CPR) of Denmark: 15 language packages and a language-neutral specification.
deutschland-krankenversichertennummer	Validate the Health Insurance Number (KVNR) of Germany: 15 language packages and a language-neutral specification.
ecuador-cedula-de-identidad	Validate the Identity Card Number of Ecuador: 15 language packages and a language-neutral specification.
eesti-isikukood	Validate the Personal Identification Code (IK) of Estonia: 15 language packages and a language-neutral specification.
eire-individual-health-identifier	Validate the Individual Health Identifier (IHI) of Eire: 15 language packages and a language-neutral specification.
ellada-dematerialised-securities-system	Validate the Dematerialised Securities System (DSS) Investor Share Code of Greece: 15 language packages and a language-neutral specification.
england-national-health-service-number	Validate the National Health Service (NHS) Number of England: 15 language packages and a language-neutral specification.
espana-codigo-de-identificacion-fiscal	Validate the Tax Identification Number of Spain: 15 language packages and a language-neutral specification.
espana-tarjeta-sanitaria-individual	Validate the Individual Health Card (TSI) of Spain: 15 language packages and a language-neutral specification.
france-numero-d-identification-au-repertoire	Validate the French Social Security Number (NIR) of France: 15 language packages and a language-neutral specification.
ghana-card-personal-identification-number	Validate the Ghana Card Personal Identification Number (PIN) of Ghana: 15 language packages and a language-neutral specification.
guatemala-codigo-unico-de-identificacion	Validate the Unique Identification Code (CUI) of Guatemala: 15 language packages and a language-neutral specification.
hanguk-jumin-deungnok-beonho	Validate the Resident Registration Number (RRN) of South Korea: 15 language packages and a language-neutral specification.
hong-kong-identity-card	Validate the Hong Kong Identity Card Number of Hong Kong: 15 language packages and a language-neutral specification.
hrvatska-osobni-identifikacijski-broj	Validate the Personal Identification Number (OIB) of Croatia: 15 language packages and a language-neutral specification.
indonesia-nomor-induk-kependudukan	Validate the Population Identification Number (NIK) of Indonesia: 15 language packages and a language-neutral specification.
iran-kod-e-melli	Validate the National Code of Iran: 15 language packages and a language-neutral specification.
island-kennitala	Validate the Personal Identity Code (Kennitala) of Iceland: 15 language packages and a language-neutral specification.
italia-codice-fiscale	Validate the Italian Fiscal Code (CF) of Italy: 15 language packages and a language-neutral specification.
ityopya-fayda-identification-number	Validate the Fayda Identification Number (FIN) of Ethiopia: 15 language packages and a language-neutral specification.
kenya-kra-personal-identification-number	Validate the KRA Personal Identification Number (PIN) of Kenya: 15 language packages and a language-neutral specification.
kypros-national-passport-number	Validate the Kypros Passport Number of Kypros: 15 language packages and a language-neutral specification.
kyrgyzstan-zheke-identifikatsiyalyk-nomer	Validate the Personal Identification Number (PIN) of Kyrgyzstan: 15 language packages and a language-neutral specification.
latvija-personas-kods	Validate the Personal Code of Latvia: 15 language packages and a language-neutral specification.
libya-al-raqm-al-watani	Validate the National Number of Libya: 15 language packages and a language-neutral specification.
liechtenstein-national-identity-card-number	Validate the National Identity Card Number of Liechtenstein: 15 language packages and a language-neutral specification.
liechtenstein-passport-number	Validate the National Passport Number of Liechtenstein: 15 language packages and a language-neutral specification.
lietuva-asmens-kodas	Validate the Personal Code of Lithuania: 15 language packages and a language-neutral specification.
lietuva-pasas	Validate the Lithuanian Passport Number of Lithuania: 15 language packages and a language-neutral specification.
luxembourg-matricule	Validate the National Identification Number (Matricule) of Luxembourg: 15 language packages and a language-neutral specification.
magyarorszag-taj-szam	Validate the Social Security Identification Sign (TAJ) of Hungary: 15 language packages and a language-neutral specification.
malaysia-kad-pengenalan	Validate the MyKad Number (NRIC) of Malaysia: 15 language packages and a language-neutral specification.
malta-national-identification-number	Validate the National Identification Number of Malta: 15 language packages and a language-neutral specification.
malta-passport-number	Validate the National Passport Number of Malta: 15 language packages and a language-neutral specification.
mauritius-national-identity-card-number	Validate the National Identity Card Number of Mauritius: 15 language packages and a language-neutral specification.
mexico-clave-unica-de-registro-de-poblacion	Validate the Unique Population Registry Code (CURP) of Mexico: 15 language packages and a language-neutral specification.
misr-al-raqm-al-qawmi	Validate the National Number of Egypt: 15 language packages and a language-neutral specification.
mocambique-numero-unico-de-identificacao-tributaria	Validate the Single Tax Identification Number (NUIT) of Mozambique: 15 language packages and a language-neutral specification.
mongol-registriin-dugaar	Validate the Civil Registration Number of Mongolia: 15 language packages and a language-neutral specification.
nederland-burgerservice-nummer	Validate the Citizen Service Number (BSN) of Netherlands: 15 language packages and a language-neutral specification.
nederland-identiteitskaart-nummer	Validate the National Identity Card Number of Netherlands: 15 language packages and a language-neutral specification.
nederland-paspoort-nummer	Validate the National Passport Number of Netherlands: 15 language packages and a language-neutral specification.
nigeria-national-identification-number	Validate the National Identification Number (NIN) of Nigeria: 15 language packages and a language-neutral specification.
nihon-kojin-bango	Validate the Individual Number (My Number) of Japan: 15 language packages and a language-neutral specification.
norge-fodselsnummer	Validate the Birth Number / 11-digit Personal ID of Norway: 15 language packages and a language-neutral specification.
osterreich-sozialversicherungsnummer	Validate the Social Insurance Number (SVNR) of Austria: 15 language packages and a language-neutral specification.
ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami	Validate the Personal Identification Number of an Individual (PINFL) of Uzbekistan: 15 language packages and a language-neutral specification.
pakistan-computerized-national-identity-card	Validate the Computerized National Identity Card Number (CNIC) of Pakistan: 15 language packages and a language-neutral specification.
peru-documento-nacional-de-identidad	Validate the National Identity Document (DNI) of Peru: 15 language packages and a language-neutral specification.
pilipinas-philhealth-identification-number	Validate the PhilHealth Identification Number (PIN) of Philippines: 15 language packages and a language-neutral specification.
pilipinas-philsys-card-number	Validate the PhilSys Card Number (PCN) of Philippines: 15 language packages and a language-neutral specification.
polska-numer-identyfikacji-podatkowej	Validate the Tax Identification Number (NIP) of Poland: 15 language packages and a language-neutral specification.
polska-pesel	Validate the National Identification Number (PESEL) of Poland: 15 language packages and a language-neutral specification.
portugal-numero-de-identificacao-fiscal	Validate the Tax Identification Number (NIF) of Portugal: 15 language packages and a language-neutral specification.
portugal-passaporte	Validate the National Passport Number of Portugal: 15 language packages and a language-neutral specification.
prathet-thai-lek-prajam-tua-prachachon	Validate the National Identification Number of Thailand: 15 language packages and a language-neutral specification.
qatar-al-raqm-al-shakhsi	Validate the Qatar ID Number (QID) of Qatar: 15 language packages and a language-neutral specification.
qazaqstan-zheke-saikestendiru-nomiri	Validate the Individual Identification Number (IIN) of Kazakhstan: 15 language packages and a language-neutral specification.
republica-dominicana-cedula-de-identidad-y-electoral	Validate the Identity and Electoral Card of Dominican Republic: 15 language packages and a language-neutral specification.
romania-cod-numeric-personal	Validate the Personal Numerical Code (CNP) of Romania: 15 language packages and a language-neutral specification.
romania-pasaport	Validate the National Passport Number of Romania: 15 language packages and a language-neutral specification.
rossiya-snils	Validate the Individual Insurance Account Number (SNILS) of Russia: 15 language packages and a language-neutral specification.
sakartvelo-piradi-nomeri	Validate the Personal Number of Georgia: 15 language packages and a language-neutral specification.
schweiz-ahv-nummer	Validate the Swiss Social Security Number (AHV/AVS Number) of Switzerland: 15 language packages and a language-neutral specification.
senegal-carte-d-identite-biometrique-cedeao	Validate the ECOWAS Biometric Identity Card Number of Senegal: 15 language packages and a language-neutral specification.
senegal-numero-d-identification-national	Validate the National Identification Number (NIN) of Senegal: 15 language packages and a language-neutral specification.
singapore-national-registration-identity-card	Validate the National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) of Singapore: 15 language packages and a language-neutral specification.
slovenija-emso	Validate the Unique Master Citizen Number (EMŠO) of Slovenia: 15 language packages and a language-neutral specification.
slovensko-pas	Validate the National Passport Number of Slovakia: 15 language packages and a language-neutral specification.
slovensko-rodne-cislo	Validate the Birth Number / Personal Number of Slovakia: 15 language packages and a language-neutral specification.
south-africa-identity-number	Validate the South African Identity Number of South Africa: 15 language packages and a language-neutral specification.
sri-lanka-national-identity-card	Validate the National Identity Card Number (NIC) of Sri Lanka: 15 language packages and a language-neutral specification.
suomi-henkilotunnus	Validate the Personal Identity Code (HETU) of Finland: 15 language packages and a language-neutral specification.
sverige-personnummer	Validate the Personal Identity Number of Sweden: 15 language packages and a language-neutral specification.
taiwan-guomin-shenfenzheng-tongyi-bianhao	Validate the National Identification Card Number of Taiwan: 15 language packages and a language-neutral specification.
tuaisceart-eireann-health-and-care-number	Validate the Health and Care (H&C) Number of Tuaisceart Eireann: 15 language packages and a language-neutral specification.
turkiye-tc-kimlik-numarasi	Validate the Turkish Republic Identity Number of Turkey: 15 language packages and a language-neutral specification.
uganda-national-identification-number	Validate the National Identification Number (NIN) of Uganda: 15 language packages and a language-neutral specification.
ukrayina-rnokpp	Validate the Taxpayer Registration Card Number (RNOKPP) of Ukraine: 15 language packages and a language-neutral specification.
united-kingdom-national-health-service-number	Validate the National Health Service (NHS) Number of United Kingdom: 15 language packages and a language-neutral specification.
united-kingdom-national-insurance-number	Validate the National Insurance Number (NINO) of United Kingdom: 15 language packages and a language-neutral specification.
united-states-social-security-number	Validate the Social Security Number (SSN) of United States: 15 language packages and a language-neutral specification.
uruguay-cedula-de-identidad	Validate the Identity Card Number of Uruguay: 15 language packages and a language-neutral specification.
viet-nam-can-cuoc-cong-dan	Validate the Citizen Identification Number (CCCD) of Viet Nam: 15 language packages and a language-neutral specification.
yisrael-teudat-zehut	Validate the Israeli Identity Number of Israel: 15 language packages and a language-neutral specification.
zambia-national-registration-card-number	Validate the National Registration Card (NRC) Number of Zambia: 15 language packages and a language-neutral specification.
zhongguo-jumin-shenfenzheng-haoma	Validate the Resident Identity Card Number of China: 15 language packages and a language-neutral specification.
zimbabwe-national-registration-number	Validate the National Registration Number of Zimbabwe: 15 language packages and a language-neutral specification.
REPOS
}

running_pid() {
  local pid
  pid=$(cat "$PID_FILE" 2>/dev/null) || return 1
  [ -n "$pid" ] && ps -p "$pid" -o command= 2>/dev/null | grep -q 'create-repos\.sh run' && echo "$pid"
}

# Prints done, empty (repository without content), missing, or unknown (GitHub not reachable, ...).
repo_state() {
  local out
  if out=$(gh repo view "$ORG/$1" --json isEmpty --jq .isEmpty 2>&1 </dev/null); then
    if [ "$out" = false ]; then echo "done"; else echo empty; fi
  elif echo "$out" | grep -q 'Could not resolve to a Repository'; then echo missing
  else echo unknown; fi
}

publish() {   # crate, description, state
  local c=$1 desc=$2 state=$3 sha err
  sha=$(git subtree split --prefix="$c" "$COMMIT" 2>/dev/null </dev/null | tail -1)
  if [ -z "$sha" ]; then say "FAILED split $c"; return 1; fi
  if [ -n "$DRY_RUN" ]; then say "DRY-RUN would create $c ($state) and push $sha"; return 0; fi
  if [ "$state" = missing ]; then
    if ! err=$(gh repo create "$ORG/$c" --public --description "$desc" 2>&1 </dev/null); then
      say "FAILED create $c: $err"; return 1
    fi
  fi
  if ! err=$(git push -q "git@github.com:$ORG/$c.git" "$sha:refs/heads/main" 2>&1 </dev/null); then
    say "FAILED push $c: $err"; return 1
  fi
  say "CREATED $c $sha"
}

run() {
  local other pass failed c desc state wait_s sleeper=
  if other=$(running_pid) && [ "$other" != $$ ]; then echo "Already running (process $other)."; exit 1; fi
  git cat-file -e "$COMMIT^{commit}" 2>/dev/null || { echo "Commit $COMMIT is not in this repository."; exit 1; }
  gh auth status >/dev/null 2>&1 || { echo "gh is not logged in, or GitHub is not reachable."; exit 1; }
  echo $$ > "$PID_FILE"
  trap '[ -n "$sleeper" ] && kill "$sleeper" 2>/dev/null; rm -f "$PID_FILE"; say STOPPED; exit 0' TERM INT
  # Keep the computer from idle sleep while this runs. Closing a laptop lid still pauses it.
  command -v caffeinate >/dev/null && caffeinate -i -w $$ &
  for ((pass = 1; pass <= MAX_PASSES; pass++)); do
    failed=0
    while IFS=$'\t' read -r c desc <&3; do
      [ "$(repo_state "$c")" = "done" ] && continue
      wait_s=$((MIN_WAIT + RANDOM % (MAX_WAIT - MIN_WAIT + 1)))
      say "sleeping $wait_s s before $c"
      sleep "$wait_s" & sleeper=$!
      wait "$sleeper"; sleeper=
      state=$(repo_state "$c")     # look again: it may have been created meanwhile
      case $state in
        done) continue ;;
        unknown) say "FAILED look-up of $c"; failed=$((failed + 1)) ;;
        *) publish "$c" "$desc" "$state" || failed=$((failed + 1)) ;;
      esac
    done 3< <(repos)
    if [ "$failed" = 0 ]; then say "DONE"; rm -f "$PID_FILE"; return 0; fi
    say "pass $pass ended with $failed failed"
  done
  say "GAVE UP after $MAX_PASSES passes; see the FAILED lines above"
  rm -f "$PID_FILE"
  return 1
}

status() {
  local pid list total left
  if pid=$(running_pid); then echo "Running (process $pid)."; else echo "Not running."; fi
  if list=$(gh repo list "$ORG" --limit 5000 --json name,isEmpty --jq '.[] | select(.isEmpty | not) | .name' 2>&1); then
    total=$(repos | wc -l | tr -d ' ')
    left=$(repos | cut -f1 | grep -vxF -f <(echo "$list"))
    if [ -z "$left" ]; then echo "All $total repositories are created."
    else
      echo "$((total - $(echo "$left" | wc -l))) of $total repositories created. Next: $(echo "$left" | head -1)"
    fi
  else echo "Could not ask GitHub: $list"; fi
  echo "Log: $LOG"
  [ -f "$LOG" ] && tail -5 "$LOG"
  return 0
}

case ${1:-} in
  run) run ;;
  start)
    if pid=$(running_pid); then echo "Already running (process $pid)."; exit 1; fi
    nohup /bin/bash "$self" run >> "$LOG" 2>&1 </dev/null &
    sleep 5
    if pid=$(running_pid); then echo "Started (process $pid). Log: $LOG"
    else echo "Did not start:"; tail -3 "$LOG"; exit 1; fi ;;
  stop)
    if pid=$(running_pid); then kill "$pid" && echo "Stopping process $pid."; else echo "Not running."; fi ;;
  status) status ;;
  *) sed -n '2,/^$/p' "$self" | sed 's/^# \{0,1\}//'; exit 2 ;;
esac
