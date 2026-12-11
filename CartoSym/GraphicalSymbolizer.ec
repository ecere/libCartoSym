/******************************************************************************
 Styling of GraphicalElements from Cascading Style Sheets
******************************************************************************/
public import IMPORT_STATIC "ecrt"

import "GraphicalElement"

import "CartoStyle"

// NOTE: We should probably split these into separate classes for Shapes, Text, Images as they are used to style different things
public class GraphicalSymbolizerMask : InstanceMask
{
public:
   // Generic styles
   bool visibility         :1: 0;
   bool opacity            :1: 1;
   bool brightness         :1: 2;
   bool saturation         :1: 3;
   bool scaling            :1: 4;
   bool position           :1: 5;   // Transformation will use 3 bits for now...
   bool rotation           :1: 6;
   bool zOrder             :1: 7;
   bool fontFace           :1: 8;
   bool fontSize           :1: 9;
   bool fontBold           :1:10;
   bool fontItalic         :1:11;
   bool fontColor          :1:12;
   bool fontOpacity        :1:13;
   bool fontOutlineColor   :1:14;
   bool fontOutlineSize    :1:15;
   bool fontOutlineOpacity :1:16;

   void print(File out)
   {
      out.Print("{");
      if(visibility)             out.Print(" visibility");
      if(opacity)                out.Print(" opacity");
      if(brightness)             out.Print(" brightness");
      if(saturation)             out.Print(" saturation");
      if(scaling)                out.Print(" scaling");
      if(position)               out.Print(" position");
      if(rotation)               out.Print(" rotation");
      if(zOrder)                 out.Print(" zOrder");
      if(fontFace)               out.Print(" fontFace");
      if(fontSize)               out.Print(" fontSize");
      if(fontBold)               out.Print(" fontBold");
      if(fontItalic)             out.Print(" fontItalic");
      if(fontColor)              out.Print(" fontColor");
      if(fontOpacity)            out.Print(" fontOpacity");
      if(fontOutlineSize)        out.Print(" fontOutlineSize");
      if(fontOutlineColor)       out.Print(" fontOutlineColor");
      if(fontOutlineOpacity)     out.Print(" fontOutlineOpacity");
      out.Print(" }");
   }
};

public class ShapeStyleMask : GraphicalSymbolizerMask
{
public:
   // Shapes Styles
   bool fillPattern        :1:17;
   bool fillColor          :1:18;
   bool fillOpacity        :1:19;
   bool fillStippleStyle   :1:20;
   bool fillHatchStyle     :1:21;
   bool fillGradient       :1:22;
   bool strokePattern      :1:23;
   bool strokeOpacity      :1:24;
   bool strokeWidth        :1:25;
   bool strokeColor        :1:26;
   bool strokeCenterWidth  :1:27;
   bool strokeCenterColor  :1:28;
   bool strokeCenterOpacity:1:29;
   bool strokeCasingWidth  :1:30;
   bool strokeCasingColor  :1:31;
   bool strokeCasingOpacity:1:32;
   bool strokeJoin         :1:33;
   bool strokeCap          :1:34;
   bool strokeDashPattern  :1:35;

   void print(File out)
   {
      out.Print("{");
      if(fillPattern)            out.Print(" fillPattern");
      if(fillColor)              out.Print(" fillColor");
      if(fillOpacity)            out.Print(" fillOpacity");
      if(fillStippleStyle)       out.Print(" fillStippleStyle");
      if(fillHatchStyle)         out.Print(" fillHatchStyle");
      if(fillGradient)           out.Print(" fillGradient");
      if(strokePattern)          out.Print(" strokePattern");
      if(strokeOpacity)          out.Print(" strokeOpacity");
      if(strokeWidth)            out.Print(" strokeWidth");
      if(strokeColor)            out.Print(" strokeColor");
      if(strokeCenterWidth)      out.Print(" strokeCenterWidth");
      if(strokeCenterColor)      out.Print(" strokeCenterColor");
      if(strokeCenterOpacity)    out.Print(" strokeCenterOpacity");
      if(strokeCasingWidth)      out.Print(" strokeCasingWidth");
      if(strokeCasingColor)      out.Print(" strokeCasingColor");
      if(strokeCasingOpacity)    out.Print(" strokeCasingOpacity");
      if(strokeJoin)             out.Print(" strokeJoin");
      if(strokeCap)              out.Print(" strokeCap");
      if(strokeDashPattern)      out.Print(" strokeDashPattern");
      out.Print(" }");
   }
};


public class TextStyleMask : GraphicalSymbolizerMask
{
public:
   // Text Styles
   bool text               :1:17;
   bool alignmentHorzAlign :1:18;
   bool alignmentVertAlign :1:19;

   void print(File out)
   {
      out.Print("{");
      if(text)                   out.Print(" text");
      if(fontFace)               out.Print(" fontFace");
      if(fontSize)               out.Print(" fontSize");
      if(fontBold)               out.Print(" fontBold");
      if(fontItalic)             out.Print(" fontItalic");
      if(fontColor)              out.Print(" fontColor");
      if(fontOpacity)            out.Print(" fontOpacity");
      if(fontOutlineSize)        out.Print(" fontOutlineSize");
      if(fontOutlineColor)       out.Print(" fontOutlineColor");
      if(fontOutlineOpacity)     out.Print(" fontOutlineOpacity");
      if(alignmentHorzAlign)     out.Print(" alignmentHorzAlign");
      if(alignmentVertAlign)     out.Print(" alignmentVertAlign");
      out.Print(" }");
   }
};

public class ImageStyleMask : GraphicalSymbolizerMask
{
public:
   // Image Styles
   bool imagePath          :1:17;
   bool imageId            :1:18;
   bool imageUrl           :1:19;
   bool imageExt           :1:20;
   bool imageType          :1:21;
   bool imageSprite        :1:22;
   bool tint               :1:23;
   bool hotSpot            :1:24;
   bool blackTint          :1:25;
   bool size               :1:26;

   void print(File out)
   {
      out.Print("{");
      if(imageId)                out.Print(" imageId");
      if(imagePath)              out.Print(" imagePath");
      if(imageUrl)               out.Print(" imageUrl");
      if(imageExt)               out.Print(" imageExt");
      if(imageType)              out.Print(" imageType");
      if(imageSprite)            out.Print(" imageSprite");
      if(tint)                   out.Print(" tint");
      if(hotSpot)                out.Print(" hotSpot");
      if(blackTint)              out.Print(" blackTint");
      if(size)                   out.Print(" size");
      out.Print(" }");
   }
};

public enum GraphicalSymbolizerKind : GraphicalSymbolizerMask
{
   zOrder = GraphicalSymbolizerMask { zOrder = true },
   visibility = GraphicalSymbolizerMask { visibility = true },
   scaling = GraphicalSymbolizerMask { scaling = true },
   position = GraphicalSymbolizerMask { position = true },
   rotation = GraphicalSymbolizerMask { rotation = true },
   opacity = GraphicalSymbolizerMask { opacity = true },
   brightness = GraphicalSymbolizerMask { brightness = true },
   saturation = GraphicalSymbolizerMask { saturation = true },
   transform = GraphicalSymbolizerMask { scaling = true, position = true, rotation = true },
   font = GraphicalSymbolizerMask
   {
      fontFace = true, fontSize = true, fontBold = true, fontItalic = true, fontColor = true, fontOpacity = true,
      fontOutlineSize = true, fontOutlineColor = true, fontOutlineOpacity = true
   },
   fontFace = GraphicalSymbolizerMask { fontFace = true },
   fontSize = GraphicalSymbolizerMask { fontSize = true },
   fontBold = GraphicalSymbolizerMask { fontBold = true },
   fontItalic = GraphicalSymbolizerMask { fontItalic = true },
   fontColor = GraphicalSymbolizerMask { fontColor = true },
   fontOpacity = GraphicalSymbolizerMask { fontOpacity = true },
   fontOutline = GraphicalSymbolizerMask { fontOutlineSize = true, fontOutlineColor = true, fontOutlineOpacity = true },
   fontOutlineSize = GraphicalSymbolizerMask { fontOutlineSize = true },
   fontOutlineColor = GraphicalSymbolizerMask { fontOutlineColor = true },
   fontOutlineOpacity = GraphicalSymbolizerMask { fontOutlineOpacity = true }
};

public enum ShapeSymbolizerKind : GraphicalSymbolizerKind
{
   fill = ShapeStyleMask { fillPattern = true, fillColor = true, fillOpacity = true, fillStippleStyle = true, fillHatchStyle = true, fillGradient = true },
   fillPattern = ShapeStyleMask { fillPattern = true },
   fillColor = ShapeStyleMask { fillColor = true },
   fillOpacity = ShapeStyleMask { fillOpacity = true },
   fillStippleStyle = ShapeStyleMask { fillStippleStyle = true },
   fillHatchStyle = ShapeStyleMask { fillHatchStyle = true },
   fillGradient = ShapeStyleMask { fillGradient = true },
   stroke = ShapeStyleMask {
      strokePattern = true, strokeOpacity = true, strokeWidth = true, strokeColor = true, strokeCenterWidth = true, strokeCenterColor = true, strokeCenterOpacity = true,
      strokeCasingWidth = true, strokeCasingColor = true, strokeCasingOpacity = true, strokeJoin = true, strokeCap = true, strokeDashPattern = true
   },
   strokePattern = ShapeStyleMask { strokePattern = true },
   strokeOpacity = ShapeStyleMask { strokeOpacity = true },
   strokeWidth = ShapeStyleMask { strokeWidth = true },
   strokeColor = ShapeStyleMask { strokeColor = true },
   strokeCenter = ShapeStyleMask { strokeCenterColor = true, strokeCenterWidth = true, strokeCenterOpacity = true },
   strokeCenterWidth = ShapeStyleMask { strokeCenterWidth = true },
   strokeCenterColor = ShapeStyleMask { strokeCenterColor = true },
   strokeCenterOpacity = ShapeStyleMask { strokeCenterOpacity = true },
   strokeCasing = ShapeStyleMask { strokeCasingColor = true, strokeCasingWidth = true, strokeCasingOpacity = true },
   strokeCasingWidth = ShapeStyleMask { strokeCasingWidth = true },
   strokeCasingColor = ShapeStyleMask { strokeCasingColor = true },
   strokeCasingOpacity = ShapeStyleMask { strokeCasingOpacity = true },
   strokeJoin = ShapeStyleMask { strokeJoin = true },
   strokeCap = ShapeStyleMask { strokeCap = true },
   strokeDashPattern = ShapeStyleMask { strokeDashPattern = true }
};

public enum TextSymbolizerKind : GraphicalSymbolizerKind
{
   text = TextStyleMask { text = true },
   alignment = TextStyleMask { alignmentHorzAlign = true, alignmentVertAlign = true },
   alignmentHorzAlign = TextStyleMask { alignmentHorzAlign = true },
   alignmentVertAlign = TextStyleMask { alignmentVertAlign = true }
};

public enum ImageStyleKind : GraphicalSymbolizerKind
{
   image = ImageStyleMask { imagePath = true, imageId = true, imageUrl = true, imageExt = true, imageType = true, imageSprite = true },
   imageId = ImageStyleMask { imageId = true },
   imagePath = ImageStyleMask { imagePath = true },
   imageUrl = ImageStyleMask { imageUrl = true },
   imageExt = ImageStyleMask { imageExt = true },
   imageType = ImageStyleMask { imageType = true },
   imageSprite = ImageStyleMask { imageSprite = true },
   tint = ImageStyleMask { tint = true },
   hotSpot = ImageStyleMask { hotSpot = true },
   blackTint = ImageStyleMask { blackTint = true },
   size = ImageStyleMask { size = true }
};

// TODO: Replace these by class reflection

Map<String, GraphicalSymbolizerKind> graphicSymbolizerIdentifierMap
{ [
   { "visibility", visibility },
   { "opacity", opacity },
   { "brightness", brightness },
   { "saturation", saturation },
   { "scaling", scaling },
   { "position", position },
   { "position.x", position },
   { "position.y", position },
   { "position2D", position },
   { "position2D.x", position },
   { "position2D.y", position },
   { "orientation2D", rotation },
   { "transform", transform },
   { "zOrder", zOrder },
   { "font", font },
   { "font.face", fontFace },
   { "font.size", fontSize },
   { "font.bold", fontBold },
   { "font.italic", fontItalic },
   { "font.color", fontColor },
   { "font.color.r", fontColor },
   { "font.color.g", fontColor },
   { "font.color.b", fontColor },
   { "font.opacity", fontOpacity },
   { "font.outline", fontOutline },
   { "font.outline.size", fontOutlineSize },
   { "font.outline.color", fontOutlineColor },
   { "font.outline.color.r", fontOutlineColor },
   { "font.outline.color.g", fontOutlineColor },
   { "font.outline.color.b", fontOutlineColor },
   { "font.outline.opacity", fontOutlineOpacity }
] };

Map<String, ShapeSymbolizerKind> shapeSymbolizerIdentifierMap
{ [
   { "fill", fill },
   { "fill.pattern", fillPattern },
   { "fill.color", fillColor },
   { "fill.color.r", fillColor },
   { "fill.color.g", fillColor },
   { "fill.color.b", fillColor },
   { "fill.opacity", fillOpacity },
   { "fill.stipple", fillStippleStyle },
   { "fill.hatch", fillHatchStyle },
   { "fill.gradient", fillGradient },
   { "stroke", stroke },
   { "stroke.pattern", strokePattern },
   { "stroke.join", strokeJoin },
   { "stroke.cap", strokeCap },
   { "stroke.dashPattern", strokeDashPattern },
   { "stroke.opacity", strokeOpacity },
   { "stroke.color", strokeColor },
   { "stroke.color.r", strokeColor },
   { "stroke.color.g", strokeColor },
   { "stroke.color.b", strokeColor },
   { "size", strokeWidth }, // For Dot::size mapping
   { "color", strokeColor }, // For Dot::color mapping
   { "stroke.width", strokeWidth },
   { "stroke.casing", strokeCasing },
   { "stroke.casing.width", strokeCasingWidth },
   { "stroke.casing.color", strokeCasingColor },
   { "stroke.casing.color.r", strokeCasingColor },
   { "stroke.casing.color.g", strokeCasingColor },
   { "stroke.casing.color.b", strokeCasingColor },
   { "stroke.casing.opacity", strokeCasingOpacity },
   { "stroke.center", strokeCenter },
   { "stroke.center.width", strokeCenterWidth },
   { "stroke.center.color", strokeCenterColor },
   { "stroke.center.color.r", strokeCenterColor },
   { "stroke.center.color.g", strokeCenterColor },
   { "stroke.center.color.b", strokeCenterColor },
   { "stroke.center.opacity", strokeCenterOpacity }
] };

Map<String, TextSymbolizerKind> textSymbolizerIdentifierMap
{ [
   { "text", text },
   { "font", font },
   { "font.face", fontFace },
   { "font.size", fontSize },
   { "font.bold", fontBold },
   { "font.italic", fontItalic },
   { "font.color", fontColor },
   { "font.color.r", fontColor },
   { "font.color.g", fontColor },
   { "font.color.b", fontColor },
   { "font.opacity", fontOpacity },
   { "font.outline", fontOutline },
   { "font.outline.size", fontOutlineSize },
   { "font.outline.color", fontOutlineColor },
   { "font.outline.color.r", fontOutlineColor },
   { "font.outline.color.g", fontOutlineColor },
   { "font.outline.color.b", fontOutlineColor },
   { "font.outline.opacity", fontOutlineOpacity },
   { "alignment", alignment },
   { "alignment.horzAlign", alignmentHorzAlign },
   { "alignment.vertAlign", alignmentVertAlign }
] };

Map<String, ImageStyleKind> imageSymbolizerIdentifierMap
{ [
   { "image", image },
   { "image.path", imagePath },
   { "image.id", imageId},
   { "image.url", imageUrl},
   { "image.ext", imagePath},
   { "image.type", imageType},
   { "image.sprite", imageSprite},
   { "hotSpot", hotSpot },
   { "hotSpot.x", hotSpot },
   { "hotSpot.y", hotSpot },
   { "tint", tint },
   { "tint.r", tint },
   { "tint.g", tint },
   { "tint.b", tint },
   { "blackTint", blackTint },
   { "blackTint.r", blackTint },
   { "blackTint.g", blackTint },
   { "blackTint.b", blackTint },
   { "size", size },
   { "size.x", size },
   { "size.y", size }
] };


Map<GraphicalSymbolizerKind, const String> stringFromMaskMap
{ [
   { opacity,     "opacity" },
   { visibility,  "visibility" },
   { brightness,  "brightness" },
   { saturation,  "saturation" },
   { zOrder,      "zOrder" },
   { scaling,     "scaling" },
   { position,    "position" },
   { rotation,    "orientation2D" },
   { transform,   "transform" }
] };


Map<ShapeSymbolizerKind, const String> shapeStringFromMaskMap
{ [
   { fill, "fill" },
   { fillPattern, "fill.pattern" },
   { fillColor, "fill.color" },
   { fillOpacity, "fill.opacity" },
   { fillStippleStyle, "fill.stippleStyle" },
   { fillHatchStyle, "fill.hatchStyle" },
   { fillGradient, "fill.gradient" },
   { stroke, "stroke" },
   { strokePattern, "stroke.pattern" },
   { strokeOpacity, "stroke.opacity" },
   { strokeColor, "stroke.color" },
   { strokeWidth, "stroke.width" },
   { strokeCasing, "stroke.casing" },
   { strokeCasingWidth, "stroke.casing.width" },
   { strokeCasingColor, "stroke.casing.color" },
   { strokeCasingOpacity, "stroke.casing.opacity" },
   { strokeCenter, "stroke.center" },
   { strokeCenterWidth, "stroke.center.width" },
   { strokeCenterColor, "stroke.center.color" },
   { strokeCenterOpacity, "stroke.center.opacity" },
   { strokeJoin, "stroke.join" },
   { strokeCap, "stroke.cap" },
   { strokeDashPattern, "stroke.dashPattern"  }
] };

Map<TextSymbolizerKind, const String> textStringFromMaskMap
{ [
   { alignment, "alignment" },
   { alignmentHorzAlign, "alignment.horzAlign" },
   { alignmentVertAlign, "alignment.vertAlign" },
   { text, "text" },
   { font, "font" },
   { fontFace, "font.face" },
   { fontSize, "font.size" },
   { fontBold, "font.bold" },
   { fontItalic, "font.italic" },
   { fontColor, "font.color" },
   { fontOpacity, "font.opacity" },
   { fontOutline, "font.outline" },
   { fontOutlineSize, "font.outline.size" },
   { fontOutlineColor, "font.outline.color" },
   { fontOutlineOpacity, "font.outline.opacity" }
] };

Map<ImageStyleKind, const String> imageStringFromMaskMap
{ [
   { image, "image" },
   { imageId, "image.id" },
   { imagePath, "image.path" },
   { imageUrl, "image.url" },
   { imageExt, "image.ext" },
   { imageType, "image.type" },
   { imageSprite, "image.sprite" },
   { hotSpot, "hotSpot"},
   { tint, "tint" },
   { blackTint, "blackTint" },
   { size, "size" }
] };


public struct GraphicalSymbolizerEvaluator : CQL2Evaluator
{
   void applyStyle(GraphicalSymbolizer object, GraphicalSymbolizerMask mSet, const FieldValue value, int unit, CQL2TokenType assignType)
   {
      object.applyStyle(mSet, value, unit, assignType);
   }
};
public class GraphicalSymbolizer : struct
{
public:
   int zOrder;
   bool visibility;
   float opacity;
   float brightness;
   float saturation;
   Transform transform;

   visibility = true;
   opacity = 1.0;
   brightness = 1.0;
   saturation = 1.0;
   transform.scaling = { 1, 1, 1 };
   transform.orientation = { 1, 0, 0, 0 };

   // Internal...
   ExpFlags flags;

   //return sym for visualization classes
   public GraphicalSymbolizer ::build(CartoStyle styleSheet, CQL2Evaluator evaluator, Class stylesClass)
   {
      GraphicalSymbolizer symbolizer = eInstance_New(stylesClass ? stylesClass : class(GraphicalSymbolizer));
      GraphicalSymbolizerMask m = 0xffffffffffffffff;
      ExpFlags flg = 0;
      if(styleSheet)
      {
         m = (GraphicalSymbolizerMask)styleSheet.list.apply(symbolizer, m, evaluator, &flg);
      }
      if(m) symbolizer.applyDefaults(m);
      symbolizer.flags = flg;
      return symbolizer;
   }

   public GraphicalSymbolizer ::build2(CartoStyle styleSheet, CQL2Evaluator evaluator, Class stylesClass, InstanceMask * fm)
   {
      GraphicalSymbolizer symbolizer = eInstance_New(stylesClass ? stylesClass : class(GraphicalSymbolizer));
      GraphicalSymbolizerMask m = 0xffffffffffffffff;
      ExpFlags flg = 0;
      if(styleSheet)
      {
         m = (GraphicalSymbolizerMask)styleSheet.list.apply2(symbolizer, m, evaluator, &flg, fm);
      }
      else if(fm)
         *fm = 0;
      if(m) symbolizer.applyDefaults(m);
      symbolizer.flags = flg;
      return symbolizer;
   }

   private void applyDefaults(GraphicalSymbolizerMask mask)
   {
      if(mask.opacity) opacity = 1.0;
      if(mask.visibility) visibility = true;
   }

   private void applyStyle(GraphicalSymbolizerKind mSet, const FieldValue value, int unit, CQL2TokenType assignType)
   {
      switch(mSet)
      {
         case opacity: opacity = (float)value.r; break;
         case visibility:
         {
            switch(value.type.type)
            {
               case integer: visibility = (bool)value.i; break;
               case text: visibility = !strcmpi(value.s, "true") ? true : false; break;
            }
            break;
         }
         case zOrder: zOrder = (int)value.i; break;
         case scaling: transform.scaling = { (float)value.r, (float)value.r, 1 }; break;
         case rotation: { /* REVIEW: FIXME: Quaternion q; q.Roll(value.r); transform.orientation = q; */break; }
      }
   }
}

public class ShapeSymbolizer : GraphicalSymbolizer
{
   // Properties...
   Fill fill { };
   Stroke stroke { };
public:
   property Stroke stroke
   {
      set { delete stroke; stroke = value; }
      get { return stroke; }
   };

   property Fill fill
   {
      set { delete fill; fill = value; }
      get { return fill; }
   };

   //return sym for visualization classes
   public ShapeSymbolizer ::build(CartoStyle styleSheet, CQL2Evaluator evaluator)
   {
       return (ShapeSymbolizer)GraphicalSymbolizer::build(styleSheet, evaluator, class(ShapeSymbolizer));
   }

   private void applyDefaults(ShapeStyleMask mask)
   {
      if(mask.fillColor) fill.color = white;
      if(mask.strokeColor) stroke.color = black;
      GraphicalSymbolizer::applyDefaults(mask);
   }

   private void applyStyle(ShapeSymbolizerKind mSet, const FieldValue value, int unit, CQL2TokenType assignType)
   {
      switch(mSet)
      {
         //pattern needs special code
         //case fillPattern: if(!fill.pattern) fill.pattern = { }; break;
         case fillColor: fill.color = (Color)value.i; break;
         case fillOpacity: fill.opacity = (float)value.r; break;
         case fillStippleStyle: fill.stipple = (StippleType)value.i; break;
         case fillHatchStyle: fill.hatch = (HatchType)value.i; break;
         case fillGradient: fill.gradient = value.b; break;
         case strokePattern: stroke.pattern = { }; break;
         case strokeOpacity: stroke.opacity = (float)value.r; break;
         case strokeColor: stroke.color = (Color)value.i; break;
         case strokeWidth: stroke.width = value.type.type == real ? (float)value.r : value.type.type == integer ? value.i : 0; stroke.widthUnit = (GraphicalUnit)unit; break;
         case strokeCasingWidth:  stroke.casing.width = (float)value.r; stroke.casing.widthUnit = (GraphicalUnit)unit; break;
         case strokeCasingColor:  stroke.casing.color = (Color)value.i; break;
         case strokeCasingOpacity:stroke.casing.opacity = (float)value.r; break;
         case strokeCenterWidth:  stroke.center.width = (float)value.r; stroke.center.widthUnit = (GraphicalUnit)unit; break;
         case strokeCenterColor:  stroke.center.color = (Color)value.i; break;
         case strokeCenterOpacity:stroke.center.opacity = (float)value.r; break;
         case strokeJoin: stroke.join = (LineJoin)value.i; break;
         case strokeCap: stroke.cap = (LineCap)value.i; break;
         case strokeDashPattern: stroke.dashes = value.b; break;
         default: GraphicalSymbolizer::applyStyle(mSet, value, unit, assignType);
      }
   }
}

public class TextSymbolizer : GraphicalSymbolizer
{
public:
   // Properties..
   String text;
   GEFont font { outline = { } }; //eventually, Font
   Alignment2D alignment { };

   //return sym for visualization classes
   public TextSymbolizer ::build(CartoStyle styleSheet, CQL2Evaluator evaluator, Class stylesClass)
   {
       return (TextSymbolizer)GraphicalSymbolizer::build(styleSheet, evaluator, class(TextSymbolizer));
   }

   private void applyDefaults(TextStyleMask mask)
   {
      if(mask.fontFace) font.face = CopyString("Arial");
      if(mask.fontSize) font.size = 10;
      GraphicalSymbolizer::applyDefaults(mask);
   }

   private void applyStyle(TextSymbolizerKind mSet, const FieldValue value, int unit, CQL2TokenType assignType)
   {
      switch(mSet)
      {
         case text: text = CopyString(value.s); break;
         case fontFace: font.face = CopyString(value.s); break;
         case fontSize: font.size = (float)value.r; break;
         case fontBold: font.bold = (bool)value.i; break;
         case fontItalic: font.italic = (bool)value.i; break;
         case fontColor: font.color = (Color)value.i; break;
         case fontOpacity: font.opacity = (float)value.r; break;
         case fontOutlineSize: font.outline.size = (float)value.r; break;
         case fontOutlineColor: font.outline.color = (Color)value.i; break;
         case fontOutlineOpacity: font.outline.opacity = (float)value.r; break;
         case alignmentHorzAlign: alignment.horzAlign = (HAlignment)value.i; break;
         case alignmentVertAlign: alignment.vertAlign = (VAlignment)value.i; break;
         default: GraphicalSymbolizer::applyStyle(mSet, value, unit, assignType);
      }
   }
}

public class ImageSymbolizer : GraphicalSymbolizer
{
public:
   // Properties..
   ImageResource image { };
   Color tint;
   Color blackTint;
   Pointf hotSpot { };
   Pointf size { };

   //return sym for visualization classes
   public ImageSymbolizer ::build(CartoStyle styleSheet, CQL2Evaluator evaluator, Class stylesClass)
   {
       return (ImageSymbolizer)GraphicalSymbolizer::build(styleSheet, evaluator, class(ImageSymbolizer));
   }

   private void applyDefaults(ImageStyleMask mask)
   {
      GraphicalSymbolizer::applyDefaults(mask);
   }
   private void applyStyle(ImageStyleKind mSet, const FieldValue value, int unit, CQL2TokenType assignType)
   {
      switch(mSet)
      {
         case imageId:     image.id = CopyString(value.s); break;
         case imagePath:   image.path = CopyString(value.s); break;
         case imageUrl:    image.url = CopyString(value.s); break;
         case imageExt:    image.ext = CopyString(value.s); break;
         case imageType:   image.type = CopyString(value.s); break;
         case imageSprite: image.sprite = CopyString(value.s); break;
         case tint: tint = (Color)value.i; break;
         case blackTint: blackTint = (Color)value.i; break;
         // FIXME:
         //case hotSpot: image.hotSpot = value.b; break; //maybe hotSpotX, hotSpotY???
         default: GraphicalSymbolizer::applyStyle(mSet, value, unit, assignType);
      }
   }
}
