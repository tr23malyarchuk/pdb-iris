Class Web.TeacherSOAP Extends %SOAP.WebService
{
  Parameter SERVICENAME = "TeacherSOAPService";

  Parameter NAMESPACE = "http://tempuri.org";

  Parameter USECLASSNAMESPACES = 1;

  /// 1. Create a new teacher (returns ID or error)
  Method CreateTeacher(
    fullName As %String(REQUIRED=1),
    degree As %String,
    scienceDegree As %String,
    position As %String
  ) As %String [WebMethod]
  {
    Set obj = ##class(User.Teacher).%New()
    Set obj.FullName = fullName
    Set obj.Info.Degree = degree
    Set obj.Info.ScienceDegree = scienceDegree
    Set obj.Info.Position = position

    Set sc = obj.%Save()
    If $$$ISERR(sc) {
      Quit "ERROR: "_$System.Status.GetErrorText(sc)
    }
    Quit obj.%Id()
  }

  /// 2. Edit an existing teacher by ID (returns "UPDATED" or error)
  Method UpdateTeacher(
    id As %String(REQUIRED=1),
    fullName As %String,
    degree As %String,
    scienceDegree As %String,
    position As %String
  ) As %String [WebMethod]
  {
    Set obj = ##class(User.Teacher).%OpenId(id)
    If '$IsObject(obj) {
      Quit "ERROR: Teacher not found"
    }
    If fullName '= "" Set obj.FullName = fullName
    If degree '= "" Set obj.Info.Degree = degree
    If scienceDegree '= "" Set obj.Info.ScienceDegree = scienceDegree
    If position '= "" Set obj.Info.Position = position

    Set sc = obj.%Save()
    If $$$ISERR(sc) {
      Quit "ERROR: "_$System.Status.GetErrorText(sc)
    }
    Quit "UPDATED"
  }

  /// 3. Delete a teacher by ID (returns "DELETED" or error)
  Method DeleteTeacher(id As %String(REQUIRED=1)) As %String [WebMethod]
  {
    If '##class(User.Teacher).%ExistsId(id) {
      Quit "ERROR: Teacher not found"
    }
    Set sc = ##class(User.Teacher).%DeleteId(id)
    If $$$ISERR(sc) {
      Quit "ERROR: "_$System.Status.GetErrorText(sc)
    }
    Quit "DELETED"
  }

  /// 4. Get teacher information by ID (returns info or "NOT_FOUND")
  Method GetTeacherInfo(id As %String(REQUIRED=1)) As %String [WebMethod]
  {
    Set obj = ##class(User.Teacher).%OpenId(id)
    If '$IsObject(obj) {
      Quit "NOT_FOUND"
    }
    Quit obj.FullName_" | "_obj.Info.Degree_" | "_obj.Info.Position
  }
}
