--description:ïÚÊ¦ ----- ÔËïÚ½»ÈÎÎñNPC£¨ò¿ÓÈÄ¹£©
--author:ÈÙ½¯·É
--data:2004.7.27

function main()
	tasks = 
	{
		{"§æi H­ng thŞnh","renwu1";show=1},
		{"S¸ch ch­ hÇu","renwu2";show=0}
	}
	if (HaveNormalItem(3,83,0,0)>=1) then
		SayTask(11415,tasks)
	
	else
         Talk(1,"no",11416)
	end;
end;
		      
function renwu1()
	if (HaveNormalItem(3,83,0,0)>=1) then
		local playername=GetName()
		DelNormalItem(3,83,0,0)
		local i=random(1,15)
		if(i<=5)then
			AddTongAttr(0,100)
			Msg2Player("L·nh ®Şa cña b¹n nhËn ®­îc phÇn th­ëng 100 ®iÓm h­ng thŞnh.")
			AddGlobalCountNews("<color=green>"..playername.."<color>lÊy Ngäc tû ra,  nhËn ®­îc phÇn th­ëng<color=green>100 ®iÓm h­ng thŞnh<color>",1)
		elseif(i<=9)then
			AddTongAttr(0,200)
			Msg2Player("L·nh ®Şa cña b¹n nhËn ®­îc phÇn th­ëng 200 ®iÓm h­ng thŞnh.")
			AddGlobalCountNews("<color=green>"..playername.."<color>lÊy Ngäc tû ra nhËn ®­îc phÇn phÇn th­ëng<color=green>200 ®iÓm h­ng thŞnh<color>.",1)
		elseif(i<=12)then
			AddTongAttr(0,300)
			Msg2Player("L·nh ®Şa cña b¹n nhËn ®­îc phÇn th­ëng 300 ®iÓm h­ng thŞnh.")
			AddGlobalCountNews("<color=green>"..playername.."<color>lÊy Ngäc tû ra nhËn ®­îc phÇn phÇn th­ëng<color=green>300 ®iÓm h­ng thŞnh<color>.",1)
		elseif(i<=14)then
			AddTongAttr(0,400)
			Msg2Player("L·nh ®Şa cña b¹n nhËn ®­îc phÇn th­ëng 400 ®iÓm h­ng thŞnh.")
			AddGlobalCountNews("<color=green>"..playername.."<color>lÊy Ngäc tû ra nhËn ®­îc phÇn phÇn th­ëng<color=green>400 ®iÓm h­ng thŞnh<color>.",1)
		else
			AddTongAttr(0,500)
			Msg2Player("L·nh ®Şa cña b¹n nhËn ®­îc phÇn th­ëng 500 ®iÓm h­ng thŞnh.")
			AddGlobalCountNews("<color=green>"..playername.."<color>lÊy Ngäc tû ra nhËn ®­îc phÇn phÇn th­ëng<color=green>500 ®iÓm h­ng thŞnh<color>.",1)
		end;
	else
		Talk(1,"no",11422)
	end;
	CloseDialog()
end;

function renwu2()
	if (HaveNormalItem(3,83,0,0)>=1) then
		local playername=GetName()
		DelNormalItem(3,83,0,0)
		local i=random(1,100)
		if(i<=1)then
			AddNormalItem(3,58,0,1,0,0)
			Msg2Player("B¹n nhËn ®­îc mét quyÓn s¸ch ch­ hÇu.")
			AddGlobalCountNews("<color=green>"..playername.."<color>lÊy Ngäc tû ra nhËn ®­îc phÇn th­ëng mét quyÓn <color=green>s¸ch ch­ hÇu<color>.",1)
			Talk(1,"no","<color=red>S¸ch ch­ hÇu<color> cña ng­¬i ®©y!")
		elseif(i<=2)then
			AddNormalItem(3,59,0,1,0,0)
			Msg2Player("B¹n nhËn ®­îc mét quyÓn s¸ch ch­ hÇu.")
			AddGlobalCountNews("<color=green>"..playername.."<color>lÊy Ngäc tû ra nhËn ®­îc phÇn th­ëng mét quyÓn <color=green>s¸ch ch­ hÇu<color>.",1)
			Talk(1,"no","<color=red>S¸ch ch­ hÇu<color> cña ng­¬i ®©y!")
		elseif(i<=3)then
			AddNormalItem(3,60,0,1,0,0)
			Msg2Player("B¹n nhËn ®­îc mét quyÓn s¸ch ch­ hÇu.")
			AddGlobalCountNews("<color=green>"..playername.."<color>lÊy Ngäc tû ra nhËn ®­îc phÇn th­ëng mét quyÓn <color=green>s¸ch ch­ hÇu<color>.",1)
			Talk(1,"no","<color=red>S¸ch ch­ hÇu<color> cña ng­¬i ®©y!")
		elseif(i<=4)then
			AddNormalItem(3,61,0,1,0,0)
			Msg2Player("B¹n nhËn ®­îc mét quyÓn s¸ch ch­ hÇu.")
			AddGlobalCountNews("<color=green>"..playername.."<color>lÊy Ngäc tû ra nhËn ®­îc phÇn th­ëng mét quyÓn <color=green>s¸ch ch­ hÇu<color>.",1)
			Talk(1,"no","<color=red>S¸ch ch­ hÇu<color> cña ng­¬i ®©y!")
		else
			Talk(1,"no",11417)
		end;
	else
		Talk(1,"no",11418)
	end;
end;

function no()
		CloseDialog()
end;
