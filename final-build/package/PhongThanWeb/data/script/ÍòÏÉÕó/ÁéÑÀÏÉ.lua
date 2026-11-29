--description: ¡È—¿
--author: yichuan
--date: 2005/2/28

function OnDeath()
	AddNormalItem(3,68,0,0,0,0)
	--≤ªª·”–¿∂π÷
	w,x,y=GetWorldPos()
	if(GetTeam()~=0)then
		-- ”–∂”ŒÈ(∞¸¿®÷ª”–◊‘º∫“ª∏ˆ»Àµƒ)
		local oldPlayer=PlayerIndex
		local membercount=GetTeamSize()
		-- ±È¿˙∂”÷–∂”‘±
		for i=1,membercount do
			PlayerIndex=GetTeamMember(i)
			calc_task(w)
		end
		PlayerIndex=oldPlayer
	else
		-- Œﬁ∂”ŒÈ
		calc_task(w)
	end;
end;

function calc_task(w1)
	w,x,y=GetWorldPos()
	if(w==w1)then
		local today=floor(SystemTime()/86400)
		if(today==GetTask(409))then
			local task=GetTask(408)
			if(task==6)then
				SetTask(407,0)
				SetTask(408,100000)
				Msg2Player("Bπn hoµn thµnh nhi÷m vÙ gi’t ßπi Thπch th«n")
				TopMessage("Bπn hoµn thµnh nhi÷m vÙ gi’t ßπi Thπch th«n")
			elseif(GetByte(task,1)==8)then
				local count1=GetBit(task,16)
				local count2=GetBit(task,17)
				local count3=GetBit(task,18)
				local count4=GetBit(task,19)
				local str=""
				if(count3==0)then
					SetTask(408,SetBit(task,18,1))
					str=str.."Bπn gi’t Æ≠Óc ßπi Thπch th«n,"
					count3=1
				else
					str=str.."Bπn Æ∑ gi’t ßπi Thπch th«n,"
				end
				local count=count1+count2+count3+count4
				if(count<4)then
					str=str.."Cﬂn ph∂i gi’t th™m "..(4-count).."t™n Æ«u l‹nh."
				else
					str=str.."Bπn Æ∑ hπ Æ≠Óc t t c∂ Æ«u l‹nh, hoµn thµnh nhi÷m vÙ"
					SetTask(407,0)
					SetTask(408,100000)
				end
				Msg2Player(str)
				TopMessage(str)
			end
		else
			SetTask(407,0)
			SetTask(408,0)
			TopMessage("Nhi÷m vÙ Vπn Ti™n trÀn Æ∑ qu∏ hπn")
			Msg2Player("Nhi÷m vÙ Vπn Ti™n trÀn Æ∑ qu∏ hπn")
		end
	end
end
