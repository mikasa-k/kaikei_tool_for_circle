#!/usr/bin/env perl
use strict;
use warnings;
sub to_i{
	(shift//'') =~ m/^([+-]?\d+)/o;
	int($1//0);
}
sub scancsv{
	my $is_start_body = 0;
	my $header = '';
	my (@body, @cols);
	open my $fp, '<:raw', shift;
	while (my $row = <$fp>){
		chomp $row;
		my @l = split(',', $row);
		my @u = grep{s/^\s+|\s+$//ogr ne ''}@l;
		if (scalar @u < 3){
			last if $is_start_body;
			$header .= join(',', @l)."\n";
			next;
		}
		if ($is_start_body){
			my %b;
			for (my $i = 0;$i < @cols;++$i){
				$b{$cols[$i]} = $l[$i]//'';
			}
			push(@body, \%b);
		} else {
			@cols = map{lc$_}@l;
			$is_start_body = 1;
		}
	}
	close $fp;
	{'header',$header, 'body',\@body, 'cols',\@cols};
}
sub sum_pay{
	my $data = shift;
	my %pay_list;
	foreach my $d(@{$data}){
		my $name = $d->{'担当者'}//$d->{'購入者'}//$d->{'person'}//'';
		my $finish = $d->{'財源拠出済'}//$d->{'財源拠出済み'}//$d->{'finish'}//$d->{'end'}//'';
		my $pay = $d->{'値段'}//$d->{'金額'}//$d->{'代金'}//$d->{'pay'}//$d->{'value'}//'';
		if (lc $finish ne 'true' && $finish ne '1'){
			if (exists $pay_list{$name}){
				$pay_list{$name} += to_i $pay;
			} else {
				$pay_list{$name} = to_i $pay;
			}
		}
	}
	\%pay_list;
}
sub update_csv{
	my ($file,$data,$pay_list) = @_;
	my $t = $data->{'header'};
	$t .= join(',',@{$data->{'cols'}})."\n";
	foreach my $d(@{$data->{'body'}}){
		my @l;
		push(@l,$d->{$_}) foreach @{$data->{'cols'}};
		$t .= join(',', @l)."\n";
	}
	$t .= "\n".'部員ごとに拠出・徴収するべき金額'."\n".'部員名,金額'."\n";
	while (my ($k,$v) = each(%{$pay_list})){
		$t .= join(',', $k,$v)."\n";
	}
	open my $fp, '>:raw', $file or return;
	print $fp $t;
	close $fp;
}
sub main{
	my ($argc, @argv) = @_;
	opendir my $d, '.';
	while (my $f = readdir $d){
		if (lc(substr($f,-4)) eq '.csv'){
			my $data = scancsv($f);
			my $pay_list = sum_pay($data->{'body'});
			update_csv($f, $data, $pay_list);
		}
	}
	return 0;
}
exit(main(scalar@ARGV,@ARGV));
