--description: 水
--author: yichuan
--date: 2005/3/10

function OnTimer()

  State = GetGlobalValue(2) ; -- 判断任务是否进行中
  if (State == 0) then
    return
  end;
  
  CloseMission(2);
end;

function no()
		CloseDialog()
end;