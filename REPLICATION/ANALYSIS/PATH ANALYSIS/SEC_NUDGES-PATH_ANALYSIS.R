library(lavaan)

data <- read.csv("DATA_PATH_ANALYSIS.csv")

model <- '
  # Security-aware behavior -> psychological changes
  DELTA_RSK ~ TIMES_CODE_CHANGED
  DELTA_SELF_EFFICACY ~ TIMES_CODE_CHANGED
  DELTA_TRUST ~ TIMES_CODE_CHANGED

  # Psychological changes + motivation -> behavioral intention
  DELTA_BEH_INTENTION ~ DELTA_RSK +
                        DELTA_SELF_EFFICACY +
                        DELTA_TRUST +
                        MOTIVATION_COMP
'

fit <- sem(
  model,
  data = data,
  estimator = "MLR"
)

summary(
  fit,
  standardized = TRUE,
  fit.measures = TRUE,
  rsquare = TRUE
)