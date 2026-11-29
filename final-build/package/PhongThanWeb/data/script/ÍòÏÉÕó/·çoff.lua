--description: 风
--author: yichuan
--date: 2005/3/10

function OnTimer()

  State = GetGlobalValue(4) ; -- 判断任务是否进行中
  if (State == 0) then
    return
  end;
  
  CloseMission(4);
end;

function no()
		CloseDialog()
end;