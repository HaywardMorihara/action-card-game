class_name CardOption extends PanelContainer

var card_id : String;
var card_name : String;
var card_description : String;
var count : int;
var card_image_path : String; 
var collection_view: CardCollection

const card_count_label_format : String = "x%d"

@onready var card_image : TextureRect = $CardImage as TextureRect;
@onready var card_name_label : Label = $Caption/CardName as Label;
@onready var card_count_label : Label = $Caption/CardCount as Label;

func _ready() -> void:
	card_image.texture = load(card_image_path);
	card_name_label.text = card_name;
	card_count_label.text = card_count_label_format % count;
	tooltip_text = card_description;

func initialize_from(card_id : String, count : int, source: CardCollection) -> void:
	self.card_id = card_id;
	self.count = count;
	self.card_image_path = CardDictionary.get_image_path_for_card(card_id);
	self.card_name = CardDictionary.get_card_name(card_id);
	self.card_description = CardDictionary.get_card_description(card_id);
	collection_view = source

func update_count(new_count : int) -> void:
	count = new_count;
	card_count_label.text = card_count_label_format % count;

func _get_drag_data(_pos: Vector2) -> Variant:
	if collection_view.touch_input or count <= 0:
		return null
	set_drag_preview(make_drag_preview())
	return {"source": collection_view, "card_id": card_id}

func _can_drop_data(pos: Vector2, data: Variant) -> bool:
	return collection_view._can_drop_data(pos, data)

func _drop_data(pos: Vector2, data: Variant) -> void:
	collection_view._drop_data(pos, data)

func make_drag_preview() -> TextureRect:
	var preview := TextureRect.new()
	preview.texture = card_image.texture
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return preview
