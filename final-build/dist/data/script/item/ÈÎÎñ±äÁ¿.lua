function main()
		InputDialog("NhÀp sË bi’n l≠Óng",2,"ok/ok","esc/esc")
end;

function   ok(c)
		TaskIndex = c
		InputDialog("NhÀp trﬁ bi’n l≠Óng",2,"ok/ok1","esc/esc")
end;

function   ok1(c)
		TaskValue=c
		SetTask(TaskIndex,TaskValue)
end;

function   esc()
end;
