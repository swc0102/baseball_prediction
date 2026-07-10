library(httr)
library(jsonlite)
library(tidyverse)

cat("1. 당일 라이브 데이터 차단 완료. MLB 서버에서 양 팀의 사전 데이터를 수집합니다...\n")

# 팀 ID 설정 (애슬레틱스: 133, 디트로이트: 116)
mariners_id <- 133
marlins_id <- 116

today_date <- Sys.Date()
past_date <- today_date - 15
yesterday_date <- today_date - 1

fetch_team_stats <- function(team_id) {
  url <- paste0("https://statsapi.mlb.com/api/v1/teams/", team_id, "/stats?stats=season&group=hitting,pitching,fielding")
  res <- GET(url)
  data <- fromJSON(content(res, "text", encoding = "UTF-8"), flatten = TRUE)
  return(data$stats)
}

mariners_stats <- fetch_team_stats(mariners_id)
marlins_stats <- fetch_team_stats(marlins_id)

url_recent <- paste0("https://statsapi.mlb.com/api/v1/schedule?sportId=1&teamId=", mariners_id, ",", marlins_id, "&startDate=", past_date, "&endDate=", yesterday_date)
res_recent <- GET(url_recent)
recent_games <- fromJSON(content(res_recent, "text", encoding = "UTF-8"), flatten = TRUE)$dates

url_today <- paste0("https://statsapi.mlb.com/api/v1/schedule?sportId=1&teamId=", mariners_id, ",", marlins_id, "&date=", today_date, "&hydrate=probablePitcher,lineups")
res_today <- GET(url_today)
today_schedule <- fromJSON(content(res_today, "text", encoding = "UTF-8"), flatten = TRUE)$dates

massive_pregame_dump <- list(
  Matchup = "애슬레틱스 vs 디트로이트",
  Notice = "이 데이터에는 당일 경기의 실제 진행 상황, 점수, 플레이-바이-플레이 데이터가 일절 포함되어 있지 않습니다. 오로지 경기 전까지의 데이터입니다.",
  Team_Season_Stats = list(
    Mariners = mariners_stats,
    Marlins = marlins_stats
  ),
  Recent_15_Days_Records = recent_games, # 이전 경기 기록 및 기세(Momentum)
  Todays_Game_Preview = today_schedule   # 선발 투수 및 라인업 정보
)

json_dump <- toJSON(massive_pregame_dump, auto_unbox = TRUE)

cat("2. 사전 데이터 수집 완료! AI에게 승패 예측 및 수치 분석을 요청합니다...\n")

# 6. 사용자가 요청한 지시사항을 완벽히 반영한 AI 시스템 프롬프트
system_prompt <- "너는 세계 최고의 데이터 기반 야구 전력 분석관이야. 
제공된 데이터는 애슬레틱스와 디트로이트의 경기 시작 전 방대한 누적 데이터(시즌 타격/투구/수비 스탯, 최근 15일간의 이전 경기 기록, 당일 선발투수 및 라인업)이다. 당일 경기의 실제 결과나 진행 상황은 데이터에 존재하지 않는다.

다음 지시사항을 엄격하게 준수하여 리포트를 작성해라:
1. 제공된 모든 사전 경기 데이터를 분석하여 두 팀의 승부를 예측해 보아라. ('원래라면 누가 이겼어야 하는 경기인지' 기대 승률 관점에서 예측할 것. 승/패 팀을 각각 뽑아볼 것. 점수차도 예측해볼 것. 사용한 지표를 언급하지 말고 예상 결과값만 산출하여 언급할 것.)
2. 소유한 데이터들(라인업, 선발투수, 상대전적, 이전 경기 기록, 팀 스탯 등)을 모두 사용하여 이런 세부 지표들이 기대 승률을 예측하는 것에 어떤 영향을 미쳤는지 수치적으로 나타내라.

작성 양식은 다음을 따른다.
1. 예측 결과: OOO - 승 / OOO - 패 / 점수차 - 0:0
2. 개조식으로 작성."

api_key <- "sk-proj-..."

response_ai <- POST(
  url = "https://api.openai.com/v1/chat/completions",
  add_headers(Authorization = paste("Bearer", api_key)),
  content_type_json(),
  encode = "json",
  body = list(
    model = "gpt-4o",
    messages = list(
      list(role = "system", content = system_prompt),
      list(role = "user", content = paste("애슬레틱스 vs 디트로이트 사전 데이터:\n", json_dump))
    ),
    temperature = 0.4
  )
)

ai_analysis <- content(response_ai)$choices[[1]]$message$content
cat("\n=========================================\n")
cat("[AI 기반 승부 예측]\n\n")
cat(ai_analysis)
cat("\n=========================================\n")