#!/usr/bin/env php
<?php
function scancsv(string $file):array{
	$is_start_body = 0;
	$header = '';
	$body = [];
	$cols = [];
	$fp = fopen($file, 'r');
	while (($row=fgets($fp)) !== false){
		$l = explode(',', trim($row));
		$u = [];
		foreach($l as $i)if(trim($i)!=='') $u[]=$i;
		if (count($u) < 3){
			if($is_start_body) break;
			$header .= implode(',', $l)."\n";
			continue;
		}
		if ($is_start_body){
			$b = [];
			for($i=0;$i<count($cols);++$i) $b[$cols[$i]]=$l[$i]??'';
			$body[] = $b;
		} else {
			foreach($l as $i) $cols[]=strtolower($i);
			$is_start_body = 1;
		}
	}
	fclose($fp);
	return ['header'=>$header, 'body'=>$body, 'cols'=>$cols];
}
function sum_pay(array $data):array{
	$pay_list = [];
	foreach ($data as $d){
		$name = $d['担当者']??$d['購入者']??$d['person']??'';
		$finish = $d['財源拠出済']??$d['財源拠出済み']??$d['finish']??$d['end']??'';
		$pay = $d['値段']??$d['金額']??$d['代金']??$d['pay']??$d['value']??'';
		if (strtolower($finish)!=='true' && $finish!=='1'){
			if (isset($pay_list[$name])){
				$pay_list[$name] += (int)$pay;
			} else {
				$pay_list[$name] = (int)$pay;
			}
		}
	}
	return $pay_list;
}
function update_csv(string $file, array $data, array $pay_list):void{
	$t = $data['header'];
	$t .= implode(',',$data['cols'])."\n";
	foreach ($data['body'] as $d){
		$l = [];
		foreach($data['cols']as$c) $l[]=$d[$c]??'';
		$t .= implode(',',$l)."\n";
	}
	$t .= "\n".'部員ごとに拠出・徴収するべき金額'."\n".'部員名,金額'."\n";
	foreach($pay_list as $k=>$v) $t.=implode(',', [$k,$v])."\n";
	file_put_contents($file, $t, LOCK_EX);
}
function main(int $argc, array $argv):int{
	foreach (scandir(__DIR__) as $f){
		if (str_ends_with(strtolower($f),'.csv')){
			$f = __DIR__ .'/'.$f;
			$data = scancsv($f);
			$pay_list = sum_pay($data['body']);
			update_csv($f, $data, $pay_list);
		}
	}
	return 0;
}
exit(main($argc,$argv));
