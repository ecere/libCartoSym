// CQL2JSON Support

//https://github.com/opengeospatial/styles-and-symbology/blob/main/1-core/schemas/CartoSym-JSON.schema.json
//https://github.com/opengeospatial/ogcapi-features/blob/master/cql2/standard/schema/cql2.json

public import IMPORT_STATIC "ecrt"
public import IMPORT_STATIC "SFCollections"

import "CQL2Expressions"
import "CQL2Internalization"

public CQL2Expression parseCQL2JSONExpression(const String string)
{
   CQL2Expression result = null;
   if(string)
   {
      TempFile f { buffer = (byte *)string, size = strlen(string) };
      result = parseCQL2JSONExpressionFile(f);
      f.StealBuffer();
      delete f;
   }
   return result;
}

public CQL2Expression parseCQL2JSONExpressionFile(File f)
{
   CQL2Expression result = null;
   if(f)
   {
      JSONParser parser { f = f };
      FieldValue jsonDoc {};
      if(parser.GetObject(class(FieldValue), (void**)&jsonDoc) == success)
         result = convertCQL2JSON(jsonDoc);

      jsonDoc.OnFree();
      delete parser;
   }
   return result;
}

static CQL2Expression convertCQL2JSON(FieldValue value)
{
   return convertCQL2JSONEx(value, null);
}

// fieldvalue contains the json document
public CQL2Expression convertCQL2JSONEx(FieldValue value, Class destType)
{
   CQL2Expression result = null;

   switch(value.type.type)
   {
      case integer:
      case real:
      {
         CQL2ExpConstant expConstant { constant = { value.type } }; //OnCopy instead?

         if(value.type.type == integer)
            expConstant.constant.i = value.i;
         else
            expConstant.constant.r = value.r;
         result = expConstant;
         break;
      }
      case text:
      {
         if(destType == class(Color))
            result = CQL2ExpIdentifier { identifier = CQL2Identifier { string = CopyString(value.s) } };
         else
            result = CQL2ExpString { string = CopyString(value.s) };
         break;
      }
      case array:
      {
         Array<FieldValue> values = (Array<FieldValue>)value.a;

         if(destType == class(Color))
         {
            bool isConstant = true;
            Color c = 0;
            uint shift = 16;
            int i;

            for(i = 0; i < values.count; i++)
            {
               if(values[i].type.type != integer)
               {
                  isConstant = false;
                  break;
               }
               else
                  c |= values[i].i << shift;
               shift -= 8;
               if(i >= 2)
                  break;
            }

            if(isConstant)
               result = CQL2ExpConstant { constant = { type = { integer, format = hex /*color*/ }, i = c } };
            else
            {
               CQL2ExpInstance expInst { };
               if(values.count >= 1)
               {
                  CQL2Expression r = convertCQL2JSONEx(values[0], class(int));
                  expInst.setMember2("r", 0, true, r, null, class(int), equal);
               }
               if(values.count >= 2)
               {
                  CQL2Expression g = convertCQL2JSONEx(values[1], class(int));
                  expInst.setMember2("g", 0, true, g, null, class(int), equal);
               }
               if(values.count >= 3)
               {
                  CQL2Expression b = convertCQL2JSONEx(values[2], class(int));
                  expInst.setMember2("b", 0, true, b, null, class(int), equal);
               }
               result = expInst;
            }
         }
         else if(destType == class(Pointf))
         {
            /*
            int i;
            bool isConstant = true;

            for(i = 0; i < values.count; i++)
            {
               if(values[i].type.type != real && values[i].type.type != integer)
               {
                  isConstant = false;
                  break;
               }
               if(i >= 2)
                  break;
            }

            if(isConstant)
            {
               CQL2Tuple { };
               result = ...
            }
            else
            */
            {
               CQL2ExpInstance expInst { };
               if(values.count >= 1)
               {
                  CQL2Expression x = convertCQL2JSONEx(values[0], class(double));
                  expInst.setMember2("x", 0, true, x, null, class(double), equal);
               }
               if(values.count >= 2)
               {
                  CQL2Expression y = convertCQL2JSONEx(values[1], class(double));
                  expInst.setMember2("y", 0, true, y, null, class(double), equal);
               }
               result = expInst;
            }
         }
         else if(destType && !strcmp(destType.name, "Alignment2D"))
         {
            /*
            int i;
            bool isConstant = true;

            for(i = 0; i < values.count; i++)
            {
               if(values[i].type.type != real && values[i].type.type != integer)
               {
                  isConstant = false;
                  break;
               }
               if(i >= 2)
                  break;
            }

            if(isConstant)
            {
               CQL2Tuple { };
               result = ...
            }
            else
            */
            {
               CQL2ExpInstance expInst { };
               if(values.count >= 1)
               {
                  CQL2Expression horzAlign = convertCQL2JSONEx(values[0], class(double));
                  expInst.setMember2("horzAlign", 0, true, horzAlign, null, class(double), equal);
               }
               if(values.count >= 2)
               {
                  CQL2Expression vertAlign = convertCQL2JSONEx(values[1], class(double));
                  expInst.setMember2("vertAlign", 0, true, vertAlign, null, class(double), equal);
               }
               result = expInst;
            }
         }
         else
         {
            CQL2ExpArray array { elements = {} };
            Class elType = null;

            if(destType && eClass_IsDerived(destType, class(Container)))
            {
               elType = destType.templateArgs[0].dataTypeClass;
               if(!elType)
                  elType = destType.templateArgs[0].dataTypeClass =
                     eSystem_FindClass(__thisModule, destType.templateArgs[0].dataTypeString);
            }
            for(v : values)
            {
               CQL2Expression e = convertCQL2JSONEx(v, elType);
               array.elements.Add(e);
            }
            result = array;
         }
         break;
      }
      case map:
      {
         result = convertCQL2JSONMap(value, destType);
         break;
      }
      case blob:
      {
         break;
      }
      case nil:
      {
         result = CQL2ExpIdentifier { identifier = { string = CopyString("null") } };
         break;
      }
   }
   return result;
}

static enum CQL2JSONSpecialOperationType { none, function, like, between, isNull };

static CQL2Expression convertGenericObject(FieldValue value, Class destType, bool skipType)
{
   Class type = destType;
   CQL2ExpInstance expInst { instance = { }, instanceFlags = { resolved = true }, expType = type };
   bool isGraphic = destType && (!strcmp(destType.base.name, "GraphicalElement") ||
      (destType.base.base && !strcmp(destType.base.base.name, "GraphicalElement")));

   if(skipType && destType)
      expInst.instance._class = { name = CopyString(destType.name) };

   for(v : value.m)
   {
      const String key = &v;
      const String lookUp = isGraphic && !strcmp(key, "position") ? "position2D" : key;
      CQL2Expression vExp;
      FieldValue value = v;
      DataMember member = eClass_FindDataMember(type, lookUp, type.module, null, null);
      Property prop;
      Class mDestType = null;

      if(skipType && !strcmpi(key, "type")) continue;

      if(member)
      {
         if(!member.dataTypeClass)
            member.dataTypeClass = eSystem_FindClass(type.module, member.dataTypeString);
         mDestType = member.dataTypeClass;
      }
      else if((prop = eClass_FindProperty(type, lookUp, type.module)))
      {
         if(!prop.dataTypeClass)
            prop.dataTypeClass = eSystem_FindClass(type.module, prop.dataTypeString);
         mDestType = prop.dataTypeClass;
      }
      vExp = convertCQL2JSONEx(value, mDestType);
      expInst.setMember2(key, 0, true, vExp, null, mDestType, equal);
   }
   return expInst;
}

static CQL2Expression convertCQL2JSONMap(FieldValue value, Class destType)
{
   CQL2Expression result = null;
   MapIterator<String, FieldValue> it { map = value.m };

   if(it.Index("property", false) || it.Index("sysId", false))
   {
      FieldValue v = it.data;
      if(v.type.type == text)
      {
         char * id = v.s, * dot = strchr(id, '.');

         if(dot) *dot = 0;
         result = CQL2ExpIdentifier { identifier = { string = CopyString(id) } };

         while(dot)
         {
            id = dot + 1;
            dot = strchr(id, '.');
            if(dot) *dot = 0;
            result = CQL2ExpMember { exp = result, member = { string = CopyString(id) } };
         }
      }
   }
   else if(it.Index("timestamp", false) || it.Index("date", false))
   {
      FieldValue v = it.data;
      if(v.type.type == text)
      {
         DateTime dt {};
         dt.OnGetDataFromString(v.s);
         result = CQL2ExpConstant { constant = { type = { integer, isDateTime = true }, i = (int64)(SecSince1970)dt }};
      }
   }
   else if(it.Index("interval", false))
   {
      FieldValue v = it.data;
      if(v.type.type == array && v.a.count == 2)
      {
         CQL2Instantiation inst { _class = CQL2SpecName { name = CopyString("TimeInterval")}};
         CQL2ExpInstance expInst { instance = inst };
         bool i;
         for(i = false; i <= true; i++)
         {
            CQL2Expression dateExp = null;
            if(v.a[i].type.type == text)
            {
               String dateString = v.a[i].s;
               dateExp = getDateConstantForInterval(dateString, i);
            }
            else if(v.a[i].type.type == map) // property
               dateExp = convertCQL2JSON(v.a[i]);
            if(dateExp)
               expInst.setMember(i == 0 ? "start" : "end", 0, true, dateExp );
         }
         result = expInst;
      }
   }
   else if(it.Index("op", false))
   {
      FieldValue opValue = it.data; // make case insensitive?
      FieldValue argsValue { };
      Array<FieldValue> args = (it.Index("args", false) && (argsValue = it.data, argsValue.type.type == array)) ? argsValue.a : null;
      CQL2TokenType op = opValue.type.type == text ? cql2JSONStringTokens[opValue.s] : none;
      CQL2JSONSpecialOperationType opType = none;

      // REVIEW: Should this already use internal representation or stick to standard CQL2 when loading?
      if(opValue.type.type == text && opValue.s && (op == none || op == endOfInput))
      {
         // REVIEW: Couldn't we just default top opType = function?
         if((op == none || op == endOfInput) && !opValue.s[1])
         {
            switch(opValue.s[0])
            {
               case '=': op = equal; break;
               case '<': op = smaller; break;
               case '>': op = greater; break;
               case '+': op = plus; break;
               case '-': op = minus; break;
               case '*': op = multiply; break;
               case '/': op = divide; break;
               case '%': op = modulo; break;
               case '^': opType = function; break;    // REVIEW: Should this stick to CQL2 ^ operator at this point?
               // TODO: conditionals (supported in CartoSym-JSON as an extension)
            }
         }
         else if(!strcmpi(opValue.s, "isNull"))
            opType = isNull;
         else if(!strcmpi(opValue.s, "like"))
            opType = like;
         else if(!strcmpi(opValue.s, "between"))
            opType = between;
         else
            opType = function;
      }
      if(opType == function)
      {
         CQL2ExpCall expCall { };
         const String fn = opValue.s;

         if(fn && !strcmp(fn, "^"))
            fn = "pow"; // REVIEW:

         expCall.exp = CQL2ExpIdentifier { identifier = { string = strlwr(CopyString(fn)) } };

         result = expCall;
         if(args && args.count) // Some function may not take any arguments
         {
            int i = 0;
            CQL2ExpList arguments { };

            expCall.arguments = arguments;

            for(i = 0; i < args.count && result; i++)
            {
               CQL2Expression argExp = convertCQL2JSON(args[i]);
               if(argExp)
                  arguments.Add(argExp);
               else
               {
                  result = null;
                  break;
               }
            }
            if(!result)
               delete expCall;
         }
      }
      else if(opType == between)
      {
         if(args && args.count == 3)
         {
            CQL2Expression e = convertCQL2JSON(args[0]);
            CQL2ExpBrackets betweenExp { list = { [
               CQL2ExpOperation {
                  exp1 = CQL2ExpOperation {
                     exp1 = e, op = greaterEqual, falseNullComparisons = true,
                     exp2 = convertCQL2JSON(args[1]) },
                  op = and,
                  exp2 = CQL2ExpOperation {
                     exp1 = e.copy(), op = smallerEqual, falseNullComparisons = true,
                     exp2 = convertCQL2JSON(args[2]) }
            } ] } };
            result = betweenExp;
         }
      }
      else if(opType == like)
      {
         if(args && args.count == 2)
            result = convertCQL2JSONLikeOp(args);
      }
      else if(opType == isNull)
      {
         if(args.count == 1)
         {
            CQL2ExpOperation expOp {
               exp1 = convertCQL2JSON(args[0]),
               op = equal,
               exp2 = CQL2ExpIdentifier { identifier = { string = CopyString("null") } }
            };
            result = expOp;
         }
      }
      else if(args && args.count && args.count <= 2) // All operators have at least one argument
      {
         CQL2Expression e0 = convertCQL2JSON(args[0]);
         CQL2Expression e1 = args.count > 1 ? convertCQL2JSON(args[1]) : null;

         if(!e0 || (!e1 && args.count > 1))
            delete e0, delete e1;
         else
         {
            CQL2ExpOperation expOp { op = op };
            if(args.count == 2)
            {
               if(e0 && e0._class == class(CQL2ExpOperation))
               {
                  // TODO: operation priority check?
                  CQL2ExpOperation inner = (CQL2ExpOperation)e0;
                  if(!inner.op.isComparison)
                     e0 = CQL2ExpBrackets { list = { [ e0 ] } };
               }
               if(e1 && e1._class == class(CQL2ExpOperation))
               {
                  // TODO: operation priority check?
                  CQL2ExpOperation inner = (CQL2ExpOperation)e1;
                  if(!inner.op.isComparison)
                     e1 = CQL2ExpBrackets { list = { [ e1 ] } };
               }
               expOp.exp1 = e0;
            }
            else if(op == not && e0._class == class(CQL2ExpOperation))
               e0 = CQL2ExpBrackets { list = { [ e0 ] } };  // TODO: bracket and/or
            // TODO: Handle notEqual etc. ?
            expOp.exp2 = e1 ? e1 : e0;
            result = expOp;
         }
      }
   }
   else if(it.Index("bbox", false))
   {
      FieldValue coordinates = it.data;
      Array<double> bboxArray = (Array<double>)buildDoubleArrayFromFV(coordinates, 1);
      // FIXME: We eventually will want to support 3-dimensional BBoxes with 6 values
      if(bboxArray && bboxArray.count == 4)
      {
         GeoExtent extent;
         Array<double> p1a { [ bboxArray[0], bboxArray[1] ] };
         Array<double> p2a { [ bboxArray[2], bboxArray[3] ] };
         GeoPoint p1 {};
         GeoPoint p2 {};
         Geometry * geometry = new0 Geometry[1];
         generatePointFromCoordinates(p1, p1a, 0, 0, null, false, null, 0, null);
         generatePointFromCoordinates(p2, p2a, 0, 0, null, false, null, 0, null);
         extent = { p1, p2 };
         geometry->type = bbox;
         geometry->bbox = extent;
         delete p1a; delete p2a;
         result = CQL2ExpInstance { instData = geometry, instanceFlags = { resolved = true }, expType = class(Geometry) };
         buildInstanceFromInstData(result, null, null);
      }
      delete bboxArray;
   }
   else if(it.Index("type", false))
   {
      FieldValue v = it.data;
      const String idString = v.type.type == text ? v.s : null;
      GeometryType gt = !strcmpi(idString, "POINT") ? point : !strcmpi(idString, "POLYGON") ? polygon
                      : !strcmpi(idString, "MULTIPOLYGON") ? multiPolygon : !strcmpi(idString, "LINESTRING") ? lineString
                      : !strcmpi(idString, "MULTILINESTRING") ? multiLineString : !strcmpi(idString, "MULTIPOINT") ? multiPoint
                      : !strcmpi(idString, "GEOMETRYCOLLECTION") ? geometryCollection : none;
      if(gt != none && it.Index(gt == geometryCollection ? "geometries" : "coordinates", false))
         result = convertCQL2JSONGeometry(gt, it.data);
      else
      {
         bool skipType = true;
         Class type = destType;
         if(idString)
         {
            Class t = eSystem_FindClass(destType ? destType.module : __thisModule.application, idString);
            if(t && (!destType || eClass_IsDerived(t, destType)))
               type = t;
            else
               skipType = false;
         }
         if(type)
            result = convertGenericObject(value, type, skipType);
      }
   }
   // Units
   else if(it.Index("px", false) ||
           it.Index("m", false) ||
           it.Index("pt", false) ||
           it.Index("ft", false) ||
           it.Index("pc", false) ||
           it.Index("em", false) ||
           it.Index("in", false) ||
           it.Index("cm", false) ||
           it.Index("mm", false))
   {
      FieldValue v = it.data;
      result = convertCQL2JSON(v);
      if(result._class == class(CQL2ExpConstant))
      {
         // REVIEW: For now CartoSym-CSS only supports units on constants
         CQL2ExpConstant constant = (CQL2ExpConstant)result;
         constant.unit = CQL2Identifier { string = CopyString(it.key) };
      }
   }
   // Generic classes
   else if(destType)
      result = convertGenericObject(value, destType, false);
   else
   {
      PrintLn("WARNING: Unhandled CQL2-JSON dictionary");
      for(v : value.m)
         PrintLn(&v, ": ", v);
   }
   return result;
}

static CQL2Expression convertCQL2JSONLikeOp(Array<FieldValue> args)
{
   CQL2Expression result = null;
   CQL2Expression e1 = convertCQL2JSON(args[0]), e2 = convertCQL2JSON(args[1]);
   bool ai = false, ci = false;
   CQL2ExpString expString = (CQL2ExpString)getExpStringForLike(e2, &ai, &ci);

   if(expString && expString._class == class(CQL2ExpString))
   {
      const String s = expString.string;
      bool quoted = false, foundQ = false, startP = false, endP = false, middleP = false;
      String unescaped = s ? getLikeStringPattern(s, &quoted, &foundQ, &startP, &endP, &middleP) : null;

      if(s && !foundQ && !middleP)
      {
         CQL2ExpOperation expOp { exp1 = e1, falseNullComparisons = true, exp2 = CQL2ExpString { string = unescaped } };
         if(ci)
            expOp.exp2 = CQL2ExpCall
            {
               exp = CQL2ExpIdentifier { identifier = { string = CopyString("casei") } }, arguments = { [ expOp.exp2 ] }
            };
         if(ai)
            expOp.exp2 = CQL2ExpCall
            {
               exp = CQL2ExpIdentifier { identifier = { string = CopyString("accenti") } }, arguments = { [ expOp.exp2 ] }
            };

         expOp.op = (startP && endP) ? stringContains : startP ? stringEndsWith : endP ? stringStartsWith : equal;
         result = expOp;
      }
      else
         delete unescaped;
   }

   if(!result)
   {
      // Fallback approach
      CQL2ExpCall expCall
      {
         exp = CQL2ExpIdentifier { identifier = { string = CopyString("like") } },
         arguments = { [ e1, e2 ] }
      };
      result = expCall;
   }
   return result;
}

static CQL2Expression convertCQL2JSONGeometry(GeometryType gt, const FieldValue coordinatesOrGeomtries)
{
   CQL2Expression result = null;
   bool valid = false;
   Geometry * geometry = new0 Geometry[1];
   int i;

   switch(gt)
   {
      case multiPolygon:
      {
         Array<Array<Array<Array<double>>>> multiPolyArray = (Array<Array<Array<Array<double>>>>)buildDoubleArrayFromFV(coordinatesOrGeomtries, 4);
         if(multiPolyArray)
         {
            Array<Polygon> polys { size = multiPolyArray.count };
            for(i = 0; i < multiPolyArray.count; i++)
            {
               Array<Array<Array<double>>> polygon = multiPolyArray[i];
               Polygon * poly = &polys[i];
               generatePolygonFromCoordinates(poly, polygon, false, null, 0, null);
               delete polygon;
            }
            geometry->type = multiPolygon;
            geometry->multiPolygon = polys;
            geometry->subElementsOwned = true;  // REVIEW: This was needed to avoid crash
            delete multiPolyArray;
            valid = true;
         }
         break;
      }
      case polygon:
      {
         Array<Array<Array<double>>> polygonsArray = (Array<Array<Array<double>>>)buildDoubleArrayFromFV(coordinatesOrGeomtries, 3);
         if(polygonsArray)
         {
            generatePolygonFromCoordinates(geometry->polygon, polygonsArray, false, null, 0, null);
            geometry->type = polygon;
            geometry->subElementsOwned = true;  // REVIEW: This was needed to avoid crash
            delete polygonsArray;
            valid = true;
         }
         break;
      }
      case lineString:
      {
         Array<Array<double>> lineArray = (Array<Array<double>>)buildDoubleArrayFromFV(coordinatesOrGeomtries, 2);
         if(lineArray)
         {
            generateLineStringFromCoordinates(geometry->lineString, lineArray, false, null, 0, null);
            geometry->type = lineString;
            geometry->subElementsOwned = true;  // REVIEW: This was needed to avoid crash

            delete lineArray;
            valid = true;
         }
         break;
      }
      case multiLineString:
      {
         Array multiLineArray = buildDoubleArrayFromFV(coordinatesOrGeomtries, 3);
         if(multiLineArray)
         {
            Array<LineString> lines { size = multiLineArray.count };
            for(i = 0; i < multiLineArray.count; i++)
            {
               Array<Array<double>> lineString = (Array<Array<double>>)multiLineArray[i];
               generateLineStringFromCoordinates(lines[i], lineString, false, null, 0, null);
               delete lineString;
            }
            geometry->type = multiLineString;
            geometry->multiLineString = lines;
            geometry->subElementsOwned = true;  // REVIEW: This was needed to avoid crash
            delete multiLineArray;
            valid = true;
         }
         break;
      }
      case point:
      {
         Array<double> pointArray = (Array<double>)buildDoubleArrayFromFV(coordinatesOrGeomtries, 1);
         if(pointArray && pointArray.count >= 2)
         {
            generatePointFromCoordinates(geometry->point, pointArray, 0, 0, null, false, null, 0, null);
            geometry->type = point;
            valid = true;
         }
         delete pointArray;
         break;
      }
      case multiPoint:
      {
         Array<Array<double>> pointsArray = (Array<Array<double>>)buildDoubleArrayFromFV(coordinatesOrGeomtries, 2);
         if(pointsArray)
         {
            Array<GeoPoint> points { size = pointsArray.count };
            for(i=0; i<pointsArray.count;i++)
            {
               Array<double> point = pointsArray[i];
               if(point && point.count >= 2)
                  generatePointFromCoordinates(points[i], point, i, 0, null, false, null, 0, null);
               delete point;
            }
            geometry->type = multiPoint;
            geometry->multiPoint = points;
            geometry->subElementsOwned = true;  // REVIEW: This was needed to avoid crash
            delete pointsArray;
            valid = true;
         }
         break;
      }
      case geometryCollection:
      {
         Array<FieldValue> collectionArray = coordinatesOrGeomtries.type.type == array ? coordinatesOrGeomtries.a : null;
         if(collectionArray)
         {
            Array<Geometry> geomCollection { size = collectionArray.count };
            // CQL2ExpArray collectionExpArray { elements = {} };
            for(i = 0; i < collectionArray.count; i++)
            {
               CQL2Expression geomExp = convertCQL2JSON(collectionArray[i]);
               if(geomExp && geomExp._class == class(CQL2ExpInstance))
               {
                  // should always enter here
                  CQL2ExpInstance instExp = (CQL2ExpInstance)geomExp;
                  Geometry * geom = instExp.instData;
                  if(geom) geomCollection[i] = *geom;
                  instExp.instData = null; // only instData at collection level?
                  delete geomExp;
                  //collectionExpArray.elements.Add(geomExp);
               }
               delete geomExp;
            }
            geometry->geometryCollection = geomCollection;
            geometry->type = geometryCollection;
            geometry->subElementsOwned = true;  // REVIEW: This was needed to avoid crash
            valid = true;
         }
      }
   }
   if(valid)
   {
      result = CQL2ExpInstance { instData = geometry, instanceFlags = { resolved = true }, expType = class(Geometry) };
      buildInstanceFromInstData(result, null, null);
   }
   else
      delete geometry;
   return result;
}

static Map<String, CQL2TokenType> cql2JSONStringTokens
{ [
   { "<=", smallerEqual },
   { ">=", greaterEqual },
   { "is", is },
   { "<>", notEqual },
   { "not", not },
   { "and", and },
   { "or", or },
   { "in", in },
   { "between", between },
   { "like", like },
   { "div", intDivide }
] };


static Array buildDoubleArrayFromFV(const FieldValue value, int depth)
{
   Array result = null;
   if(value && value.type.type == array && value.a && value.a._class == class(Array<FieldValue>))
   {
      Array<FieldValue> a = (Array<FieldValue>)value.a;
      Class c =
         depth == 4 ? class(Array<Array<Array<Array<double>>>>) :
         depth == 3 ? class(Array<Array<Array<double>>>) :
         depth == 2 ? class(Array<Array<double>>) :
                      class(Array<double>);
      int i;

      result = eInstance_New(c);
      result.size = a.count;
      for(i = 0; i < a.count; i++)
      {
         if(depth > 1)
         {
            ((Array<Array>)result)[i] = buildDoubleArrayFromFV(a[i], depth - 1);
         }
         else
         {
            ((Array<double>)result)[i] = a[i].type.type == real ? a[i].r : a[i].type.type == integer ? a[i].i : 0;
         }
      }
   }
#ifdef _DEBUG
   else
      PrintLn("WARNING: Unexpected input building double array");
#endif
   return result;
}

/*
static int getArrayDepth(const FieldValue value)
{
   return value.type.type == array && value.a ?
      1 + (value.a.count ? getArrayDepth(value.a[0]) : 0) :
      0;
}
*/
