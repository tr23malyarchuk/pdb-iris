Class Web.TeacherREST Extends %CSP.REST
{
  Parameter CONTENTTYPE = "application/json";

  Parameter CHARSET = "utf-8";

  XData UrlMap [XMLNamespace = "http://intersystems.com"]
  {
<Routes>
    <Route Url="/teachers" Method="GET" Call="GetAllTeachers"/>
    <Route Url="/teacher/:id" Method="GET" Call="GetTeacher"/>
    <Route Url="/teacher" Method="POST" Call="CreateTeacher"/>
    <Route Url="/teacher/:id" Method="PUT" Call="UpdateTeacher"/>
    <Route Url="/teacher/:id" Method="DELETE" Call="DeleteTeacher"/>
</Routes>
  }

  // Get the list of all teachers
  // GET /teachers
  ClassMethod GetAllTeachers() As %Status
  {
    Set arr = []
    Set stmt = ##class(%SQL.Statement).%New()
    Do stmt.%Prepare(
        "SELECT ID, FullName, Info_Degree, Info_ScienceDegree, Info_Position FROM SQLUser.Teacher ORDER BY ID"
      )
    Set rset = stmt.%Execute()
    While rset.%Next() {
      Do arr.%Push(
          {
            "id": (rset.%Get("ID")),
            "fullName": (rset.%Get("FullName")),
            "degree": (rset.%Get("Info_Degree")),
            "scienceDegree": (rset.%Get("Info_ScienceDegree")),
            "position": (rset.%Get("Info_Position"))
          }
        )
    }
    Write arr.%ToJSON()
    Quit $$$OK
  }

  // Get one teacher by ID
  // GET /teacher/:id
  ClassMethod GetTeacher(id As %String) As %Status
  {
    Set obj = ##class(User.Teacher).%OpenId(id)
    If '$IsObject(obj) {
      Set %response.Status = "404 Not Found"
      Write {"error": "Teacher not found"}.%ToJSON()
      Quit $$$OK
    }
    Set res = {
        "id": (obj.%Id()),
        "fullName": (obj.FullName),
        "degree": (obj.Info.Degree),
        "scienceDegree": (obj.Info.ScienceDegree),
        "position": (obj.Info.Position)
      }
    Write res.%ToJSON()
    Quit $$$OK
  }

  // Create a new teacher
  // POST /teacher
  ClassMethod CreateTeacher() As %Status
  {
    Set data = {}.%FromJSON(%request.Content)
    Set obj = ##class(User.Teacher).%New()
    Set obj.FullName = data.fullName
    Set obj.Info.Degree = data.degree
    Set obj.Info.ScienceDegree = data.scienceDegree
    Set obj.Info.Position = data.position

    Set sc = obj.%Save()
    If $$$ISERR(sc) {
      Set %response.Status = "400 Bad Request"
      Write {"error": ($System.Status.GetErrorText(sc))}.%ToJSON()
      Quit $$$OK
    }
    Set %response.Status = "201 Created"
    Write {"status": "created", "id": (obj.%Id())}.%ToJSON()
    Quit $$$OK
  }

  // Update an existing teacher
  // PUT /teacher/:id
  ClassMethod UpdateTeacher(id As %String) As %Status
  {
    Set obj = ##class(User.Teacher).%OpenId(id)
    If '$IsObject(obj) {
      Set %response.Status = "404 Not Found"
      Write {"error": "Teacher not found"}.%ToJSON()
      Quit $$$OK
    }
    Set data = {}.%FromJSON(%request.Content)
    If data.%IsDefined("fullName") Set obj.FullName = data.fullName
    If data.%IsDefined("degree") Set obj.Info.Degree = data.degree
    If data.%IsDefined("scienceDegree") Set obj.Info.ScienceDegree = data.scienceDegree
    If data.%IsDefined("position") Set obj.Info.Position = data.position

    Set sc = obj.%Save()
    If $$$ISERR(sc) {
      Set %response.Status = "400 Bad Request"
      Write {"error": ($System.Status.GetErrorText(sc))}.%ToJSON()
      Quit $$$OK
    }
    Write {"status": "updated", "id": (obj.%Id())}.%ToJSON()
    Quit $$$OK
  }

  // Delete a teacher by ID
  // DELETE /teacher/:id
  ClassMethod DeleteTeacher(id As %String) As %Status
  {
    If '##class(User.Teacher).%ExistsId(id) {
      Set %response.Status = "404 Not Found"
      Write {"error": "Teacher not found"}.%ToJSON()
      Quit $$$OK
    }
    Set sc = ##class(User.Teacher).%DeleteId(id)
    If $$$ISERR(sc) {
      Set %response.Status = "400 Bad Request"
      Write {"error": ($System.Status.GetErrorText(sc))}.%ToJSON()
      Quit $$$OK
    }
    Write {"status": "deleted", "id": (id)}.%ToJSON()
    Quit $$$OK
  }
}
