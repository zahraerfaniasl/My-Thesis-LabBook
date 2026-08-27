#!/bin/bash

EXP_NAME="codriving_baseline"
AGENT_BASE="codriving"

echo "======================================================"
echo "Starting Batch Evaluation for All 5 Parts"
echo "======================================================"

# حلقه برای اجرای 5 فاز مختلف مطابق با مقاله اصلی
for PART in "1s" "2s" "3s" "4s" "5s"; do

    if [ "$PART" == "1s" ]; then
        route_list=(2 3 5 8 10 13 18 31 135 146 147 161 300 310 326 327)
        scen_config='_1'
        agent_suffix='_8_10'
    elif [ "$PART" == "2s" ]; then
        route_list=(2 3 7 12 19 22 24 25 27 136 138 161 300 320 321 322 328 329)
        scen_config='_2'
        agent_suffix='_5_10'
    elif [ "$PART" == "3s" ]; then
        route_list=(7 8 16 31 300 301 305 310 311 313 314 316 320 324 329 330 331)
        scen_config='_3'
        agent_suffix='_5_10'
    elif [ "$PART" == "4s" ]; then
        route_list=(1 8 9 12 14 15 16 28 140 145 160 311 312 317 321 323 328 331)
        scen_config='_4'
        agent_suffix='_8_10'
    elif [ "$PART" == "5s" ]; then
        route_list=(1 6 7 8 18 20 28 31 142 145 146 157 306 310 315 318)
        scen_config='_5'
        agent_suffix='_5_50'
    fi

    # ساخت نام کانفیگ داینامیک
    CONFIG_NAME="${AGENT_BASE}${agent_suffix}"

    echo ""
    echo ">>> Executing PART: $PART | Scenario: $scen_config | Agent Config: $CONFIG_NAME <<<"
    echo ""

    # اجرای مسیرهای هر فاز
    for ROUTE_ID in "${route_list[@]}"; do
        echo "Running Route ID: $ROUTE_ID"
        # ارسال 4 پارامتر به اسکریپت اجرایی
        bash run_paper.sh "$ROUTE_ID" "$EXP_NAME" "$CONFIG_NAME" "$scen_config"
    done

done

echo "All partitions and routes have been successfully evaluated!"