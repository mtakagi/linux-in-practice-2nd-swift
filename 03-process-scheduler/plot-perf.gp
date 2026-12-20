# 使い方: gnuplot -e "max_nproc=4" plot-perf.gp
set terminal pngcairo
set xlabel "プロセス数"
set xrange [0:max_nproc+1]
set yrange [0:]

set output "avg-tat.png"
set ylabel "平均ターンアラウンドタイム[秒]"
plot "cpuperf.data" using 1:2 with points pt 7 ps 0.3 notitle

set output "throughput.png"
set ylabel "スループット[プロセス/秒]"
plot "cpuperf.data" using 1:3 with points pt 7 ps 0.3 notitle
