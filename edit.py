#!/usr/bin/env python3
from os import listdir
def to_i(d):
	try:
		return int(d)
	except:
		return 0
def scancsv(file):
	is_start_body = 0
	header = ""
	body = []
	cols = []
	rows = []
	with open(file,"r",encoding="utf8",newline="\n") as fp:
		rows = fp.readlines()
	for row in rows:
		row = row.strip()
		l = row.split(",")
		u = []
		for i in l:
			if i.strip() != "": u.append(i)
		if len(u) < 3:
			if is_start_body: break
			header += ",".join(l)+"\n";
			continue
		if is_start_body:
			b = {}
			for i in range(len(cols)):
				if len(l) > i:
					b[cols[i]] = l[i]
				else:
					b[cols[i]] = ""
			body.append(b)
		else:
			for i in l: cols.append(i.lower())
			is_start_body = 1
	return {"header":header, "body":body, "cols":cols}
def sum_pay(data):
	pay_list = {}
	for d in data:
		name = ""
		for i in ["担当者","購入者","person"]:
			if i in d:
				name = d[i]
				break
		finish = ""
		for i in ["財源拠出済","財源拠出済み","finish","end"]:
			if i in d:
				finish = d[i]
				break
		pay = ""
		for i in ["値段","金額","代金","pay","value"]:
			if i in d:
				pay = d[i]
				break
		if finish.lower() != "true" and finish != "1":
			if name in pay_list:
				pay_list[name] += to_i(pay)
			else:
				pay_list[name] = to_i(pay)
	return pay_list
def update_csv(file,data,pay_list):
	t = [data["header"]]
	t.append((','.join(data["cols"]))+"\n")
	for d in data["body"]:
		l = []
		for i in data["cols"]: l.append(d[i])
		t.append((",".join(l))+"\n")
	t.append("\n部員ごとに拠出・徴収するべき金額\n部員名,金額\n")
	for k,v in pay_list.items():
		t.append(f"{k},{v}\n")
	with open(file,"w",encoding="utf8",newline="\n") as fp:
		fp.write("".join(t))
if __name__ == "__main__":
	for f in listdir("."):
		if f[-4:].lower() == ".csv":
			data = scancsv(f)
			pay_list = sum_pay(data["body"]);
			update_csv(f, data, pay_list)

