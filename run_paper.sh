#!/bin/bash

# مسیرهای اصلی پروژه
export LEADERBOARD_ROOT=simulation/leaderboard
export SCENARIO_RUNNER_ROOT=simulation/scenario_runner

export PYTHONPATH=${PWD}:/home/user/carla_client_lib/carla-0.9.10-py3.7-linux-x86_64.egg:/home/user/carla_client_lib:${PWD}/simulation/scenario_runner:${PWD}/${LEADERBOARD_ROOT}:${PWD}/${LEADERBOARD_ROOT}/team_code:${PWD}/${LEADERBOARD_ROOT}/team_code/utils

# ورودی‌ها (پارامتر چهارم برای سناریو اضافه شد)
ROUTE_ID=$1
EXP_NAME=$2
CONFIG_NAME=$3
SCEN_CONFIG=$4

export PORT=2000
export TM_PORT=2005

# تنظیم مسیرها با متغیرهای داینامیک
export ROUTES=${LEADERBOARD_ROOT}/data/evaluation_routes/town05_short_r${ROUTE_ID}.xml
export SCENARIOS=${LEADERBOARD_ROOT}/data/scenarios/town05_all_scenarios_2.json
export SCENARIOS_PARAMETER=${LEADERBOARD_ROOT}/leaderboard/scenarios/scenario_parameter${SCEN_CONFIG}.yaml

# پوشه‌بندی مجزا برای هر مسیر تا نتایج پاک نشوند
export EVAL_SETTING=route_${ROUTE_ID}_scen${SCEN_CONFIG}
export RESULT_ROOT=results/${EXP_NAME}/${EVAL_SETTING}
export CHECKPOINT_ENDPOINT=${RESULT_ROOT}/results.json
export SAVE_PATH=${RESULT_ROOT}/images

# معرفی دقیق فایل هوش مصنوعی
export TEAM_AGENT=${PWD}/simulation/leaderboard/team_code/pnp_agent_e2e.py
export TEAM_CONFIG=${PWD}/simulation/leaderboard/team_code/agent_config/pnp_config_${CONFIG_NAME}.yaml

mkdir -p ${RESULT_ROOT}
mkdir -p ${SAVE_PATH}

echo "------------------------------------------------------"
echo "🛣️  Route: $ROUTE_ID"
echo "🧠  Agent Mode: $CONFIG_NAME"
echo "🎬  Scenario Parameter: scenario_parameter${SCEN_CONFIG}.yaml"
echo "------------------------------------------------------"

# اجرای مستقیم
/home/user/miniconda/envs/v2x_client/bin/python ${LEADERBOARD_ROOT}/leaderboard/leaderboard_evaluator_parameter.py \
--scenarios=${SCENARIOS} \
--scenario_parameter=${SCENARIOS_PARAMETER} \
--routes=${ROUTES} \
--repetitions=1 \
--track=SENSORS \
--checkpoint=${CHECKPOINT_ENDPOINT} \
--agent=${TEAM_AGENT} \
--agent-config=${TEAM_CONFIG} \
--port=${PORT} \
--trafficManagerPort=${TM_PORT} \
--ego-num=1 \
--resume=0