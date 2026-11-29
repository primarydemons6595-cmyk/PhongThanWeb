--description: 火
--author: yichuan
--date: 2005/3/10

function OnTimer()

  State = GetGlobalValue(3) ; -- 判断任务是否进行中
  if (State == 0) then
    return
  end;
  
  CloseMission(3);
end;

function no()
		CloseDialog()
end;