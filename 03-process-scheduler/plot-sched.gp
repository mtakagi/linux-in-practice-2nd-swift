# plot-sched.gp  使い方: gnuplot -e "n=4" plot-sched.gp
set terminal pngcairo
set output sprintf("sched-%d.png", n)
set title sprintf("タイムスライスの可視化(並列度=%d)", n)
set xlabel "経過時間[ミリ秒]"; set xrange [0:]
set ylabel "進捗[%]";        set yrange [0:100]
plot for [i=0:n-1] sprintf("%d.data", i) with points pt 7 ps 0.3 title sprintf("負荷処理%d", i)